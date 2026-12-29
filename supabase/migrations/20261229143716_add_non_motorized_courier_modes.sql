-- RMobil: modalidades não motorizadas para entregadores
-- A alteração mantém os tipos existentes e inclui bicicleta, patinete e patins.
alter table public.driver_vehicle_profiles
  drop constraint if exists driver_vehicle_profiles_vehicle_type_check;

alter table public.driver_vehicle_profiles
  add constraint driver_vehicle_profiles_vehicle_type_check
  check (vehicle_type = any (array['car','motorcycle','bicycle','scooter','skates','walking']::text[]));

create or replace function public.register_courier(
  p_vehicle_type text,
  p_plate_number text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'Faça login para continuar.';
  end if;

  if p_vehicle_type not in ('motorcycle','car','bicycle','scooter','skates','walking') then
    raise exception 'Tipo de veículo inválido.';
  end if;

  insert into public.courier_profiles(user_id, vehicle_type, plate_number)
  values(uid, p_vehicle_type, nullif(trim(p_plate_number), ''))
  on conflict(user_id) do update
    set vehicle_type = excluded.vehicle_type,
        plate_number = excluded.plate_number;

  insert into public.user_roles(user_id, role)
  values(uid, 'courier')
  on conflict do nothing;

  return jsonb_build_object('ok', true, 'status', 'pending');
end;
$function$;

comment on function public.register_courier(text,text) is
  'Cadastro de entregador RMobil com carro, moto, bicicleta, patinete, patins ou a pé. Requer autenticação e inicia como pendente.';
