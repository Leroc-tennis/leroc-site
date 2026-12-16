-- LEROC — Gestion des résultats des compétitions
-- À exécuter une seule fois dans Supabase > SQL Editor.

create table if not exists public.competition_results (
  id uuid primary key default gen_random_uuid(),
  season_label text not null default '2026-2027',
  competition_type text not null default 'Championnat',
  team_name text not null,
  match_date date not null,
  home_team text not null,
  away_team text not null,
  home_score integer not null default 0 check (home_score >= 0),
  away_score integer not null default 0 check (away_score >= 0),
  details text,
  match_details jsonb not null default '{"singles":[],"doubles":{}}'::jsonb,
  is_published boolean not null default true,
  display_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.competition_results enable row level security;
grant select on public.competition_results to anon, authenticated;
grant insert, update, delete on public.competition_results to authenticated;

drop policy if exists "Published competition results follow site access" on public.competition_results;
create policy "Published competition results follow site access" on public.competition_results
for select to anon, authenticated using (
  is_published and exists (
    select 1 from public.site_access_settings s
    where s.section_key = 'competitions-resultats'
      and (
        s.access_level = 'public'
        or (s.access_level = 'members' and auth.uid() is not null and public.is_leroc_approved_member())
        or (s.access_level = 'admins' and auth.uid() is not null and public.is_leroc_admin())
      )
  )
);

drop policy if exists "Admins manage competition results" on public.competition_results;
create policy "Admins manage competition results" on public.competition_results
for all to authenticated using (public.is_leroc_admin())
with check (public.is_leroc_admin());

-- Migration idempotente pour les bases où la table existe déjà.
alter table public.competition_results add column if not exists match_details jsonb not null default '{"singles":[],"doubles":{}}'::jsonb;
