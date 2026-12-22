create table if not exists public.safety_incidents (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references public.ride_trips(id),
  reporter_id uuid not null references auth.users(id),
  category text not null check (category in ('emergency','harassment','accident','unsafe_driving','dispute','other')),
  description text,
  status text not null default 'open' check (status in ('open','reviewing','resolved','closed')),
  created_at timestamptz not null default now()
);
alter table public.safety_incidents enable row level security;
drop policy if exists safety_incidents_reporter_select on public.safety_incidents;
drop policy if exists safety_incidents_trip_participant_select on public.safety_incidents;
drop policy if exists safety_incidents_reporter_insert on public.safety_incidents;
create policy safety_incidents_reporter_select on public.safety_incidents
  for select to authenticated using (reporter_id=(select auth.uid()));
create policy safety_incidents_trip_participant_select on public.safety_incidents
  for select to authenticated using (exists (
    select 1 from public.ride_trips t where t.id=safety_incidents.trip_id
      and (t.customer_id=(select auth.uid()) or t.driver_id=(select auth.uid()))
  ));
create policy safety_incidents_reporter_insert on public.safety_incidents
  for insert to authenticated with check (
    reporter_id=(select auth.uid()) and exists (
      select 1 from public.ride_trips t where t.id=safety_incidents.trip_id
        and (t.customer_id=(select auth.uid()) or t.driver_id=(select auth.uid()))
    )
  );
grant select,insert on public.safety_incidents to authenticated;

create table if not exists public.safety_contacts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  contact_name text not null,
  phone text not null,
  created_at timestamptz not null default now()
);
alter table public.safety_contacts enable row level security;
drop policy if exists safety_contacts_owner_all on public.safety_contacts;
create policy safety_contacts_owner_all on public.safety_contacts
  for all to authenticated using (user_id=(select auth.uid()))
  with check (user_id=(select auth.uid()));
grant select,insert,update,delete on public.safety_contacts to authenticated;
