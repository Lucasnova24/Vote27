-- ═════════════════════════════════════════════════════════════
-- Mon Petit Vote — signalement de contenus (CGU art. 8, DSA, Apple 1.2)
-- Un utilisateur connecté peut signaler un nom de ligue ou un pseudo.
-- Les signalements ne sont lisibles que via le tableau de bord Supabase / service_role.
-- Idempotent, à lancer après schema.sql.
-- ═════════════════════════════════════════════════════════════

create table if not exists public.content_reports (
  id          uuid primary key default gen_random_uuid(),
  reporter_id uuid references auth.users(id) on delete set null,
  kind        text not null check (kind in ('league', 'pseudo')),
  league_id   uuid,
  target_label text not null check (char_length(target_label) between 1 and 80),
  reason      text check (reason is null or char_length(reason) <= 500),
  status      text not null default 'open' check (status in ('open', 'reviewed', 'dismissed')),
  created_at  timestamptz not null default now()
);

-- RLS activée sans aucune policy : aucun accès direct depuis l'app, seulement via la RPC.
alter table public.content_reports enable row level security;

create or replace function public.report_content(
  p_kind text, p_league_id uuid, p_label text, p_reason text default null
) returns void
language plpgsql
security definer set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'not authenticated' using errcode = '28000';
  end if;
  -- Limite anti-abus : 20 signalements par heure et par utilisateur.
  if (select count(*) from public.content_reports
      where reporter_id = auth.uid() and created_at > now() - interval '1 hour') >= 20 then
    raise exception 'too many reports' using errcode = '54000';
  end if;
  insert into public.content_reports (reporter_id, kind, league_id, target_label, reason)
  values (auth.uid(), p_kind, p_league_id, left(p_label, 80), left(p_reason, 500));
end;
$$;

revoke all on function public.report_content(text, uuid, text, text) from public, anon;
grant execute on function public.report_content(text, uuid, text, text) to authenticated;
