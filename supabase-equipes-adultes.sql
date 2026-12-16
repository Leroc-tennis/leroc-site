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
