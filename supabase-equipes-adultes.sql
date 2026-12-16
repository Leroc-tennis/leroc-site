-- LEROC — Gestion des équipes adultes et de leurs photos
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Les photos sont publiques en lecture ; seuls les administrateurs validés peuvent les envoyer ou les supprimer.

create table if not exists public.adult_teams (
  id text primary key,
  category text not null check (category in ('Hommes','Femmes','Mixte')),
  name text not null,
  captain text,
  championship text,
  seasons text[] not null default array['Automne','Hiver','Printemps']::text[],
  group_photo_url text,
  display_order integer not null default 0,
  updated_at timestamptz not null default now()
);

alter table public.adult_teams
  add column if not exists seasons text[] not null default array['Automne','Hiver','Printemps']::text[];

create table if not exists public.adult_team_players (
  id uuid primary key default gen_random_uuid(),
  team_id text not null references public.adult_teams(id) on delete cascade,
  first_name text not null default '',
  last_name text not null default '',
  photo_url text,
  show_photo boolean not null default true,
  display_order integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.adult_teams enable row level security;
alter table public.adult_team_players enable row level security;

grant select on public.adult_teams to anon, authenticated;
grant select on public.adult_team_players to anon, authenticated;
grant insert, update, delete on public.adult_teams to authenticated;
grant insert, update, delete on public.adult_team_players to authenticated;

drop policy if exists "Adult teams are public" on public.adult_teams;
create policy "Adult teams are public" on public.adult_teams
for select to anon, authenticated using (
  exists (
    select 1 from public.site_access_settings s
    where s.section_key = 'competitions-adultes'
      and (
        s.access_level = 'public'
        or (s.access_level = 'members' and auth.uid() is not null and public.is_leroc_approved_member())
        or (s.access_level = 'admins' and auth.uid() is not null and public.is_leroc_admin())
      )
  )
);

drop policy if exists "Admins manage adult teams" on public.adult_teams;
create policy "Admins manage adult teams" on public.adult_teams
for all to authenticated using (public.is_leroc_admin())
with check (public.is_leroc_admin());

drop policy if exists "Adult team players are public" on public.adult_team_players;
create policy "Adult team players are public" on public.adult_team_players
for select to anon, authenticated using (
  exists (
    select 1 from public.site_access_settings s
    where s.section_key = 'competitions-adultes'
      and (
        s.access_level = 'public'
        or (s.access_level = 'members' and auth.uid() is not null and public.is_leroc_approved_member())
        or (s.access_level = 'admins' and auth.uid() is not null and public.is_leroc_admin())
      )
  )
);

drop policy if exists "Admins manage adult team players" on public.adult_team_players;
create policy "Admins manage adult team players" on public.adult_team_players
for all to authenticated using (public.is_leroc_admin())
with check (public.is_leroc_admin());

insert into public.adult_teams (id, category, name, display_order) values
  ('hommes-plus-60', 'Hommes', '+60 ans', 1),
  ('hommes-plus-35', 'Hommes', '+35 ans', 2),
  ('hommes-equipe-1', 'Hommes', 'Équipe 1', 3),
  ('hommes-equipe-2', 'Hommes', 'Équipe 2', 4),
  ('hommes-equipe-3', 'Hommes', 'Équipe 3', 5),
  ('femmes-plus-35', 'Femmes', '+35 ans', 1),
  ('femmes-equipe-1', 'Femmes', 'Équipe 1', 2),
  ('femmes-equipe-2', 'Femmes', 'Équipe 2', 3),
  ('mixte-double-de-mars', 'Mixte', 'Double de Mars', 1)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('leroc-equipes', 'leroc-equipes', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set
  public = true,
  file_size_limit = 5242880,
  allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Public can view LEROC team photos" on storage.objects;
create policy "Public can view LEROC team photos" on storage.objects
for select to anon, authenticated using (bucket_id = 'leroc-equipes');

drop policy if exists "Admins upload LEROC team photos" on storage.objects;
create policy "Admins upload LEROC team photos" on storage.objects
for insert to authenticated with check (bucket_id = 'leroc-equipes' and public.is_leroc_admin());

drop policy if exists "Admins update LEROC team photos" on storage.objects;
create policy "Admins update LEROC team photos" on storage.objects
for update to authenticated using (bucket_id = 'leroc-equipes' and public.is_leroc_admin())
with check (bucket_id = 'leroc-equipes' and public.is_leroc_admin());

drop policy if exists "Admins delete LEROC team photos" on storage.objects;
create policy "Admins delete LEROC team photos" on storage.objects
for delete to authenticated using (bucket_id = 'leroc-equipes' and public.is_leroc_admin());


-- Fiches indépendantes par équipe et par période : composition, capitaine,
-- division et photo peuvent différer d'une saison à l'autre.
create table if not exists public.adult_team_season_entries (
  team_id text not null references public.adult_teams(id) on delete cascade,
  season text not null check (season in ('Automne','Hiver','Printemps')),
  captain text,
  championship text,
  group_photo_url text,
  is_active boolean not null default true,
  updated_at timestamptz not null default now(),
  primary key (team_id, season)
);

create table if not exists public.adult_team_season_players (
  id uuid primary key default gen_random_uuid(),
  team_id text not null,
  season text not null check (season in ('Automne','Hiver','Printemps')),
  first_name text not null default '',
  last_name text not null default '',
  display_order integer not null default 0,
  created_at timestamptz not null default now(),
  constraint adult_team_season_players_entry_fk
    foreign key (team_id, season)
    references public.adult_team_season_entries(team_id, season)
    on delete cascade
);

alter table public.adult_team_season_entries add column if not exists is_active boolean not null default true;
alter table public.adult_team_season_entries enable row level security;
alter table public.adult_team_season_players enable row level security;
grant select on public.adult_team_season_entries, public.adult_team_season_players to anon, authenticated;
grant insert, update, delete on public.adult_team_season_entries, public.adult_team_season_players to authenticated;

drop policy if exists "Adult season entries are public" on public.adult_team_season_entries;
create policy "Adult season entries are public" on public.adult_team_season_entries
for select to anon, authenticated using (
  exists (select 1 from public.site_access_settings s where s.section_key='competitions-adultes'
    and (s.access_level='public'
      or (s.access_level='members' and auth.uid() is not null and public.is_leroc_approved_member())
      or (s.access_level='admins' and auth.uid() is not null and public.is_leroc_admin())))
);
drop policy if exists "Admins manage adult season entries" on public.adult_team_season_entries;
create policy "Admins manage adult season entries" on public.adult_team_season_entries
for all to authenticated using (public.is_leroc_admin()) with check (public.is_leroc_admin());

drop policy if exists "Adult season players are public" on public.adult_team_season_players;
create policy "Adult season players are public" on public.adult_team_season_players
for select to anon, authenticated using (
  exists (select 1 from public.site_access_settings s where s.section_key='competitions-adultes'
    and (s.access_level='public'
      or (s.access_level='members' and auth.uid() is not null and public.is_leroc_approved_member())
      or (s.access_level='admins' and auth.uid() is not null and public.is_leroc_admin())))
);
drop policy if exists "Admins manage adult season players" on public.adult_team_season_players;
create policy "Admins manage adult season players" on public.adult_team_season_players
for all to authenticated using (public.is_leroc_admin()) with check (public.is_leroc_admin());

-- Initialise les trois fiches pour chaque équipe existante en reprenant
-- les informations déjà enregistrées, sans supprimer les anciennes données.
insert into public.adult_team_season_entries (team_id, season, captain, championship, group_photo_url)
select t.id, s.season, t.captain, t.championship, t.group_photo_url
from public.adult_teams t
cross join (values ('Automne'),('Hiver'),('Printemps')) as s(season)
on conflict (team_id, season) do nothing;

-- Reprend la composition existante dans les trois périodes pour fournir
-- une base de départ modifiable indépendamment.
insert into public.adult_team_season_players (team_id, season, first_name, last_name, display_order)
select p.team_id, s.season, p.first_name, p.last_name, p.display_order
from public.adult_team_players p
cross join (values ('Automne'),('Hiver'),('Printemps')) as s(season)
where not exists (
  select 1 from public.adult_team_season_players x
  where x.team_id=p.team_id and x.season=s.season
    and x.first_name=p.first_name and x.last_name=p.last_name
    and x.display_order=p.display_order
);
