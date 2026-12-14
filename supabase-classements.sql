-- Classements LEROC : joueurs et historiques mensuels
create table if not exists public.ranking_players (
  id uuid primary key default gen_random_uuid(),
  first_name text not null,
  last_initial text,
  birth_year integer not null check (birth_year between 1900 and 2100),
  gender text not null check (gender in ('homme','femme')),
  age_category text not null,
  display_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.ranking_monthly_results (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null references public.ranking_players(id) on delete cascade,
  season_start_year integer not null check (season_start_year between 2000 and 2100),
  month_number integer not null check (month_number between 1 and 12),
  ranking text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(player_id, season_start_year, month_number)
);
create index if not exists ranking_players_order_idx on public.ranking_players(display_order, first_name);
create index if not exists ranking_results_season_idx on public.ranking_monthly_results(season_start_year, month_number);
alter table public.ranking_players enable row level security;
alter table public.ranking_monthly_results enable row level security;
grant select on public.ranking_players, public.ranking_monthly_results to anon, authenticated;
grant insert, update, delete on public.ranking_players, public.ranking_monthly_results to authenticated;
drop policy if exists "ranking players visible by section access" on public.ranking_players;
create policy "ranking players visible by section access" on public.ranking_players for select to anon, authenticated using (
  is_active and exists (
    select 1 from public.site_access_settings s
    where s.section_key='competitions-classements'
      and (s.access_level='public'
        or (s.access_level='members' and public.is_leroc_approved_member())
        or (s.access_level='admins' and public.is_leroc_admin()))
  )
);
drop policy if exists "ranking players admins manage" on public.ranking_players;
create policy "ranking players admins manage" on public.ranking_players for all to authenticated
using (public.is_leroc_admin()) with check (public.is_leroc_admin());
drop policy if exists "ranking results visible by section access" on public.ranking_monthly_results;
create policy "ranking results visible by section access" on public.ranking_monthly_results for select to anon, authenticated using (
  exists (
    select 1 from public.ranking_players p
    join public.site_access_settings s on s.section_key='competitions-classements'
    where p.id=player_id and p.is_active
      and (s.access_level='public'
        or (s.access_level='members' and public.is_leroc_approved_member())
        or (s.access_level='admins' and public.is_leroc_admin()))
  )
);
drop policy if exists "ranking results admins manage" on public.ranking_monthly_results;
create policy "ranking results admins manage" on public.ranking_monthly_results for all to authenticated
using (public.is_leroc_admin()) with check (public.is_leroc_admin());
