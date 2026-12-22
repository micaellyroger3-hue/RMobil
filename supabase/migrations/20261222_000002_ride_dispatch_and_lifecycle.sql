create or replace function public.dispatch_ride(p_trip_id uuid)
returns integer
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_trip public.ride_trips%rowtype;
  v_count integer := 0;
begin
  if auth.uid() is null then raise exception 'É necessário entrar na conta.'; end if;
  select * into v_trip from public.ride_trips where id = p_trip_id for update;
  if not found or v_trip.customer_id <> auth.uid() then raise exception 'Solicitação não encontrada ou sem permissão.'; end if;
  if v_trip.state not in ('requested','searching') or v_trip.driver_id is not null then
    raise exception 'Esta solicitação não está disponível para distribuição.';
  end if;
  insert into public.ride_offers(trip_id, driver_id, offered_fare, driver_earning, status, expires_at)
  select v_trip.id, candidate.user_id, coalesce(v_trip.estimated_fare, 0),
         round(coalesce(v_trip.estimated_fare, 0) * 0.8, 2), 'sent', now() + interval '60 seconds'
  from (
    select d.user_id,
           power(l.latitude - (v_trip.pickup->>'latitude')::double precision, 2)
           + power(l.longitude - (v_trip.pickup->>'longitude')::double precision, 2) as distance_score
    from public.driver_vehicle_profiles d
    join public.driver_live_locations l on l.user_id = d.user_id
    where d.active = true and d.verification_state = 'approved'
      and d.vehicle_type = v_trip.ride_type
      and l.updated_at > now() - interval '90 seconds'
      and d.user_id <> v_trip.customer_id
      and not exists (select 1 from public.ride_offers old
        where old.trip_id = v_trip.id and old.driver_id = d.user_id
          and old.status in ('sent','accepted'))
    order by distance_score limit 5
  ) candidate;
  get diagnostics v_count = row_count;
  if v_count > 0 then
    update public.ride_trips set state='searching', updated_at=now() where id=v_trip.id;
    insert into public.ride_trip_events(trip_id, actor_id, event_type, details)
      values (v_trip.id, auth.uid(), 'offers_dispatched', jsonb_build_object('offers',v_count));
  end if;
  return v_count;
end;
$$;

create or replace function public.get_my_ride_offers()
returns table (offer_id uuid, trip_id uuid, pickup jsonb, dropoff jsonb, ride_type text,
  offered_fare numeric, driver_earning numeric, distance_meters integer,
  duration_seconds integer, expires_at timestamptz, requested_at timestamptz)
language sql security definer set search_path = public, pg_temp stable
as $$
  select o.id, t.id, t.pickup, t.dropoff, t.ride_type, o.offered_fare, o.driver_earning,
         t.distance_meters, t.duration_seconds, o.expires_at, t.requested_at
  from public.ride_offers o join public.ride_trips t on t.id=o.trip_id
  where auth.uid() is not null and o.driver_id=auth.uid() and o.status='sent'
    and o.expires_at > now() and t.driver_id is null and t.state in ('requested','searching')
  order by o.created_at desc;
$$;

create or replace function public.accept_ride_offer(p_offer_id uuid)
returns jsonb language plpgsql security definer set search_path = public, pg_temp
as $$
declare v_offer public.ride_offers%rowtype; v_trip public.ride_trips%rowtype;
begin
  if auth.uid() is null then raise exception 'É necessário entrar na conta.'; end if;
  select * into v_offer from public.ride_offers
    where id=p_offer_id and driver_id=auth.uid() for update;
  if not found or v_offer.status <> 'sent' or v_offer.expires_at <= now() then
    raise exception 'Oferta expirada ou indisponível.';
  end if;
  select * into v_trip from public.ride_trips where id=v_offer.trip_id for update;
  if not found or v_trip.driver_id is not null or v_trip.state not in ('requested','searching') then
    raise exception 'Outro motorista já aceitou esta solicitação.';
  end if;
  update public.ride_trips set driver_id=auth.uid(), state='accepted', accepted_at=now(), updated_at=now()
    where id=v_trip.id;
  update public.ride_offers set status='accepted', responded_at=now() where id=v_offer.id;
  update public.ride_offers set status='withdrawn', responded_at=now()
    where trip_id=v_trip.id and id<>v_offer.id and status='sent';
  insert into public.ride_trip_events(trip_id,actor_id,event_type,details)
    values(v_trip.id,auth.uid(),'driver_accepted',jsonb_build_object('offer_id',v_offer.id));
  return jsonb_build_object('trip_id',v_trip.id,'state','accepted');
end;
$$;

create or replace function public.set_driver_presence(p_online boolean,
  p_latitude double precision default null, p_longitude double precision default null,
  p_heading double precision default null, p_speed_mps double precision default null)
returns boolean language plpgsql security definer set search_path = public, pg_temp
as $$
declare v_profile public.driver_vehicle_profiles%rowtype;
begin
  if auth.uid() is null then raise exception 'É necessário entrar na conta.'; end if;
  select * into v_profile from public.driver_vehicle_profiles
    where user_id=auth.uid() and active=true and verification_state='approved'
    order by created_at desc limit 1;
  if not found then raise exception 'Seu cadastro de motorista ainda não foi aprovado.'; end if;
  if p_online then
    if p_latitude is null or p_longitude is null or p_latitude not between -90 and 90
      or p_longitude not between -180 and 180 then raise exception 'Localização inválida.'; end if;
    insert into public.driver_live_locations(user_id,latitude,longitude,heading,speed_mps,updated_at)
      values(auth.uid(),p_latitude,p_longitude,p_heading,p_speed_mps,now())
      on conflict(user_id) do update set latitude=excluded.latitude,longitude=excluded.longitude,
        heading=excluded.heading,speed_mps=excluded.speed_mps,updated_at=now();
  else
    delete from public.driver_live_locations where user_id=auth.uid();
  end if;
  return p_online;
end;
$$;

create or replace function public.get_my_ride_trips()
returns table (trip_id uuid, customer_id uuid, driver_id uuid, ride_type text, state text,
  pickup jsonb, dropoff jsonb, estimated_fare numeric, payment_method text, payment_state text,
  requested_at timestamptz, accepted_at timestamptz, started_at timestamptz, completed_at timestamptz)
language sql security definer set search_path = public, pg_temp stable
as $$
  select t.id,t.customer_id,t.driver_id,t.ride_type,t.state,t.pickup,t.dropoff,t.estimated_fare,
         t.payment_method,t.payment_state,t.requested_at,t.accepted_at,t.started_at,t.completed_at
  from public.ride_trips t
  where auth.uid() is not null and (t.customer_id=auth.uid() or t.driver_id=auth.uid())
  order by t.requested_at desc limit 50;
$$;

create or replace function public.advance_ride_state(p_trip_id uuid,p_action text)
returns text language plpgsql security definer set search_path = public, pg_temp
as $$
declare v_trip public.ride_trips%rowtype; v_next text;
begin
  if auth.uid() is null then raise exception 'É necessário entrar na conta.'; end if;
  select * into v_trip from public.ride_trips where id=p_trip_id for update;
  if not found or (v_trip.customer_id<>auth.uid() and v_trip.driver_id<>auth.uid()) then
    raise exception 'Corrida não encontrada ou sem permissão.';
  end if;
  if p_action='arriving' and v_trip.driver_id=auth.uid() and v_trip.state='accepted' then v_next:='driver_arriving';
  elsif p_action='start' and v_trip.driver_id=auth.uid() and v_trip.state in ('accepted','driver_arriving') then v_next:='in_progress';
  elsif p_action='complete' and v_trip.driver_id=auth.uid() and v_trip.state='in_progress' then v_next:='completed';
  elsif p_action='cancel' and (v_trip.customer_id=auth.uid() or v_trip.driver_id=auth.uid())
    and v_trip.state in ('requested','searching','accepted','driver_arriving') then v_next:='cancelled';
  else raise exception 'Esta ação não é permitida para o estado atual da corrida.'; end if;
  update public.ride_trips set state=v_next,
    started_at=case when v_next='in_progress' then now() else started_at end,
    completed_at=case when v_next='completed' then now() else completed_at end,
    cancelled_at=case when v_next='cancelled' then now() else cancelled_at end,
    updated_at=now() where id=p_trip_id;
  if v_next in ('completed','cancelled') then
    update public.ride_offers set status='withdrawn',responded_at=now()
      where trip_id=p_trip_id and status='sent';
  end if;
  insert into public.ride_trip_events(trip_id,actor_id,event_type,details)
    values(p_trip_id,auth.uid(),'state_changed',jsonb_build_object('from',v_trip.state,'to',v_next));
  return v_next;
end;
$$;

revoke all on function public.dispatch_ride(uuid) from public, anon;
revoke all on function public.get_my_ride_offers() from public, anon;
revoke all on function public.accept_ride_offer(uuid) from public, anon;
revoke all on function public.set_driver_presence(boolean,double precision,double precision,double precision,double precision) from public, anon;
revoke all on function public.get_my_ride_trips() from public, anon;
revoke all on function public.advance_ride_state(uuid,text) from public, anon;
grant execute on function public.dispatch_ride(uuid) to authenticated;
grant execute on function public.get_my_ride_offers() to authenticated;
grant execute on function public.accept_ride_offer(uuid) to authenticated;
grant execute on function public.set_driver_presence(boolean,double precision,double precision,double precision,double precision) to authenticated;
grant execute on function public.get_my_ride_trips() to authenticated;
grant execute on function public.advance_ride_state(uuid,text) to authenticated;
