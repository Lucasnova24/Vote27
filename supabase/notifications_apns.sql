-- ═════════════════════════════════════════════════════════════
-- Vote2027 — notifications push natives iOS (APNs)
-- À exécuter après supabase/notifications_schema.sql. Idempotent.
--
-- device_tokens : un token APNs par appareil (créé par l'app iOS quand
-- l'utilisateur active les notifications). Lu par l'Edge Function
-- `send-notifications` (service_role) qui l'appelle via APNs.
-- ═════════════════════════════════════════════════════════════

create table if not exists public.device_tokens (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users(id) on delete cascade,
  token      text not null unique,
  platform   text not null default 'ios' check (platform in ('ios')),
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create index if not exists device_tokens_user_idx on public.device_tokens (user_id);

alter table public.device_tokens enable row level security;

drop policy if exists "device_tokens: lecture des siens" on public.device_tokens;
create policy "device_tokens: lecture des siens" on public.device_tokens
  for select to authenticated using (user_id = auth.uid());

-- Pas d'écriture directe : tout passe par les fonctions ci-dessous (un token
-- peut passer d'un compte à un autre sur le même iPhone, ce que la RLS
-- empêcherait).

-- Enregistre (ou rattache au compte courant) le token de cet appareil.
create or replace function public.register_device_token(p_token text, p_platform text default 'ios')
returns void
language plpgsql
security definer set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'Non authentifié';
  end if;
  if p_token is null or length(p_token) < 32 or length(p_token) > 512 then
    raise exception 'Token invalide';
  end if;
  insert into public.device_tokens (user_id, token, platform)
  values (auth.uid(), p_token, coalesce(p_platform, 'ios'))
  on conflict (token) do update
    set user_id = auth.uid(), updated_at = now();
end;
$$;

-- Supprime le token de cet appareil (désactivation des notifications).
create or replace function public.unregister_device_token(p_token text)
returns void
language sql
security definer set search_path = public
as $$
  delete from public.device_tokens where token = p_token and user_id = auth.uid();
$$;

revoke all on function public.register_device_token(text, text) from public, anon;
revoke all on function public.unregister_device_token(text) from public, anon;
grant execute on function public.register_device_token(text, text) to authenticated;
grant execute on function public.unregister_device_token(text) to authenticated;
