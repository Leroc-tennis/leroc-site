-- LEROC — Équipes jeunes
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Les visiteurs voient les équipes selon le réglage "competitions-jeunes".
-- Seuls les administrateurs validés peuvent modifier les équipes.

create table if not exists public.youth_teams (
  id text primary key,
  category text not null,
  name text not null,
  captain text,
  note text,
  group_photo_url text,
  display_order integer not null default 0,
  updated_at timestamptz not null default now()
);

create table if not exists public.youth_team_players (
  id uuid primary key default gen_random_uuid(),
  team_id text not null references public.youth_teams(id) on delete cascade,
  first_name text not null default '',
  last_name text not null default '',
  display_order integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.youth_teams enable row level security;
alter table public.youth_team_players enable row level security;

grant select on public.youth_teams to anon, authenticated;
grant select on public.youth_team_players to anon, authenticated;
grant insert, update, delete on public.youth_teams to authenticated;
grant insert, update, delete on public.youth_team_players to authenticated;

drop policy if exists "Youth teams follow site access" on public.youth_teams;
create policy "Youth teams follow site access" on public.youth_teams
for select to anon, authenticated using (
  exists (
    select 1 from public.site_access_settings s
    where s.section_key = 'competitions-jeunes'
      and (
        s.access_level = 'public'
        or (s.access_level = 'members' and auth.uid() is not null and public.is_leroc_approved_member())
        or (s.access_level = 'admins' and auth.uid() is not null and public.is_leroc_admin())
      )
  )
);

drop policy if exists "Admins manage youth teams" on public.youth_teams;
create policy "Admins manage youth teams" on public.youth_teams
for all to authenticated using (public.is_leroc_admin())
with check (public.is_leroc_admin());

drop policy if exists "Youth players follow site access" on public.youth_team_players;
create policy "Youth players follow site access" on public.youth_team_players
for select to anon, authenticated using (
  exists (
    select 1 from public.site_access_settings s
    where s.section_key = 'competitions-jeunes'
      and (
        s.access_level = 'public'
        or (s.access_level = 'members' and auth.uid() is not null and public.is_leroc_approved_member())
        or (s.access_level = 'admins' and auth.uid() is not null and public.is_leroc_admin())
      )
  )
);

drop policy if exists "Admins manage youth players" on public.youth_team_players;
create policy "Admins manage youth players" on public.youth_team_players
for all to authenticated using (public.is_leroc_admin())
with check (public.is_leroc_admin());

insert into public.youth_teams (id, category, name, captain, note, display_order) values
  ('jeunes-8-10-orange', '8-10 ans Orange', '8-10 ans Orange', 'Jeff', null, 1),
  ('jeunes-11-12-vert-garcons', '11/12 ans Vert garçons', '11/12 ans Vert garçons', 'Jeff', null, 2),
  ('jeunes-11-12-vert-filles', '11/12 ans Vert filles', '11/12 ans Vert filles', 'Christelle', null, 3),
  ('jeunes-11-12-dur-garcons', '11/12 ans Dur garçons', '11/12 ans Dur garçons', null, 'Entente avec Mimizan', 4),
  ('jeunes-13-14-garcons', '13/14 ans garçons', '13/14 ans garçons', null, 'Composition à venir', 5),
  ('jeunes-13-14-filles', '13/14 ans filles', '13/14 ans filles', null, 'Composition à venir', 6),
  ('jeunes-15-18-garcons', '15/18 ans garçons', '15/18 ans garçons', null, 'Non engagée cette saison : manque d’effectifs', 7),
  ('jeunes-15-18-filles', '15/18 ans filles', '15/18 ans filles', null, 'Non engagée cette saison : manque d’effectifs', 8)
on conflict (id) do update set
  category = excluded.category,
  name = excluded.name,
  captain = excluded.captain,
  display_order = excluded.display_order;

-- Prénoms des joueurs déjà communiqués par le club.
-- Les noms de famille restent vides et pourront être ajoutés ultérieurement.
insert into public.youth_team_players (team_id, first_name, last_name, display_order)
select v.team_id, v.first_name, '', v.display_order
from (values
  ('jeunes-8-10-orange', 'Marley', 1),
  ('jeunes-8-10-orange', 'Raoul', 2),
  ('jeunes-8-10-orange', 'Julia', 3),
  ('jeunes-8-10-orange', 'Constant', 4),
  ('jeunes-8-10-orange', 'Lise', 5),
  ('jeunes-11-12-vert-garcons', 'Gabriel', 1),
  ('jeunes-11-12-vert-garcons', 'Lilian', 2),
  ('jeunes-11-12-vert-garcons', 'Victor', 3),
  ('jeunes-11-12-vert-filles', 'Noélie', 1),
  ('jeunes-11-12-vert-filles', 'Louise-Marie', 2),
  ('jeunes-11-12-dur-garcons', 'Milo', 1),
  ('jeunes-11-12-dur-garcons', 'Léonardo', 2)
) as v(team_id, first_name, display_order)
where not exists (
  select 1 from public.youth_team_players p
  where p.team_id = v.team_id and p.first_name = v.first_name
);

-- Les photos de groupe utiliseront le bucket déjà créé "leroc-equipes".
