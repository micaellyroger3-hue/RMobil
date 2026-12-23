-- RMobil: realtime operational events for driver dispatch, trip tracking and admin review.
do $$
begin
  if not exists (select 1 from pg_publication where pubname='supabase_realtime') then
    create publication supabase_realtime;
  end if;
end $$;
do $$
declare t text;
begin
  foreach t in array array['ride_offers','ride_trips','driver_live_locations','driver_vehicle_profiles'] loop
    if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename=t) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end $$;
alter table public.ride_offers enable row level security;
alter table public.ride_trips enable row level security;
alter table public.driver_live_locations enable row level security;
alter table public.driver_vehicle_profiles enable row level security;
