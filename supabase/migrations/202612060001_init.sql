-- AI Shield-Folio prototype schema.
-- User profile and practice account are stored in one RLS-protected row per user.
create extension if not exists pgcrypto;

create table if not exists public.user_states (
  user_id uuid primary key references auth.users(id) on delete cascade,
  state jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.user_states enable row level security;

-- Explicit Data API grants; RLS below limits every user to their own row.
grant usage on schema public to authenticated;
revoke all on table public.user_states from anon, authenticated;
grant select, insert, update on table public.user_states to authenticated;

drop policy if exists "Users can read own practice state" on public.user_states;
create policy "Users can read own practice state"
  on public.user_states for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own practice state" on public.user_states;
create policy "Users can insert own practice state"
  on public.user_states for insert to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update own practice state" on public.user_states;
create policy "Users can update own practice state"
  on public.user_states for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create table if not exists public.app_settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

insert into public.app_settings(key, value)
values (
  'core',
  '{"protectedSymbols":["005930","000660","035420","AAPL","MSFT","NVDA"],"protectionLimit":100000}'::jsonb
)
on conflict (key) do nothing;

alter table public.app_settings enable row level security;

-- Signed-in users can read settings; RLS limits writes to admins.
revoke all on table public.app_settings from anon, authenticated;
grant select, insert, update on table public.app_settings to authenticated;

create or replace function public.is_app_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin', false);
$$;

revoke all on function public.is_app_admin() from public, anon;
grant execute on function public.is_app_admin() to authenticated;

drop policy if exists "Signed-in users can read public settings" on public.app_settings;
create policy "Signed-in users can read public settings"
  on public.app_settings for select to authenticated
  using (true);

drop policy if exists "Admins can change app settings" on public.app_settings;
create policy "Admins can change app settings"
  on public.app_settings for all to authenticated
  using (public.is_app_admin())
  with check (public.is_app_admin());

create or replace function public.admin_get_users()
returns table (
  user_id uuid,
  income_range text,
  asset_range text,
  capital_range text,
  trade_count integer,
  payout_total_krw numeric,
  updated_at timestamptz
)
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_app_admin() then
    raise exception 'admin role required' using errcode = '42501';
  end if;

  return query
  select
    u.user_id,
    u.state #>> '{profile,income}' as income_range,
    u.state #>> '{profile,assets}' as asset_range,
    u.state #>> '{profile,capital}' as capital_range,
    coalesce(jsonb_array_length(u.state -> 'trades'), 0)::integer as trade_count,
    coalesce((u.state #>> '{protection,paid}')::numeric, 0) as payout_total_krw,
    u.updated_at
  from public.user_states u
  order by u.updated_at desc;
end;
$$;

revoke all on function public.admin_get_users() from public, anon;
grant execute on function public.admin_get_users() to authenticated;
