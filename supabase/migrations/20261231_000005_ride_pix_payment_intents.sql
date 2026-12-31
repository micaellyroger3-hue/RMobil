-- RMobil: base segura para cobranças Pix de corridas via provedor externo.
-- Esta migration deve ser aplicada somente após backup e configuração do provedor.
-- Nenhum segredo/token do Mercado Pago deve ser armazenado nesta tabela.

create table if not exists public.ride_payment_intents (
  id uuid primary key default gen_random_uuid(),
  ride_trip_id uuid not null references public.ride_trips(id) on delete restrict,
  payer_id uuid not null references auth.users(id) on delete restrict,
  provider text not null default 'mercadopago'
    check (provider in ('mercadopago')),
  provider_payment_id text unique,
  external_reference text not null unique,
  amount numeric(12,2) not null check (amount > 0),
  currency text not null default 'BRL' check (currency = 'BRL'),
  status text not null default 'pending'
    check (status in ('pending','processing','paid','failed','cancelled','expired','refunded')),
  pix_copy_paste text,
  pix_qr_code_base64 text,
  expires_at timestamptz,
  paid_at timestamptz,
  provider_status text,
  provider_status_detail text,
  webhook_event_id text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint ride_payment_intents_trip_once unique (ride_trip_id)
);

create index if not exists ride_payment_intents_payer_created_idx
  on public.ride_payment_intents (payer_id, created_at desc);
create index if not exists ride_payment_intents_status_idx
  on public.ride_payment_intents (status, created_at desc);

alter table public.ride_payment_intents enable row level security;

drop policy if exists "payer reads own ride payment intents" on public.ride_payment_intents;
create policy "payer reads own ride payment intents"
  on public.ride_payment_intents for select
  to authenticated
  using (payer_id = (select auth.uid()));

drop policy if exists "admins read ride payment intents" on public.ride_payment_intents;
create policy "admins read ride payment intents"
  on public.ride_payment_intents for select
  to authenticated
  using (exists (
    select 1 from public.user_roles ur
    where ur.user_id = (select auth.uid()) and ur.role = 'admin'
  ));

-- Não criar policies de INSERT/UPDATE/DELETE para authenticated:
-- criação de cobrança e confirmação de pagamento serão feitas no servidor,
-- usando Edge Functions e credenciais secretas do provedor.
