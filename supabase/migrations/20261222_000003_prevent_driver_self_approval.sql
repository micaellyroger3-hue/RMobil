drop policy if exists ride_vehicle_owner_write on public.driver_vehicle_profiles;
create policy ride_vehicle_owner_insert_pending
on public.driver_vehicle_profiles for insert to authenticated
with check (user_id=(select auth.uid()) and verification_state='pending');
create policy ride_vehicle_owner_update_pending
on public.driver_vehicle_profiles for update to authenticated
using (user_id=(select auth.uid()) and verification_state='pending')
with check (user_id=(select auth.uid()) and verification_state='pending');
create policy ride_vehicle_admin_manage
on public.driver_vehicle_profiles for all to authenticated
using (exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin'::public.account_role))
with check (exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin'::public.account_role));