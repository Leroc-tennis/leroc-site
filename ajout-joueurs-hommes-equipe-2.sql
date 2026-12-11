-- LEROC — Composition de l'équipe Hommes – Équipe 2
-- Enregistre le championnat, le capitaine et les joueurs sans doublons.

update public.adult_teams
set captain = 'Marc Lasserre',
    championship = 'Division 4 – Poule A',
    updated_at = now()
where id = 'hommes-equipe-2';

insert into public.adult_team_players (team_id, first_name, last_name, display_order)
select 'hommes-equipe-2', v.first_name, v.last_name, v.display_order
from (values
  ('Marc', 'Lasserre', 1)
) as v(first_name, last_name, display_order)
where not exists (
  select 1
  from public.adult_team_players p
  where p.team_id = 'hommes-equipe-2'
    and lower(trim(p.first_name)) = lower(trim(v.first_name))
    and lower(trim(p.last_name)) = lower(trim(v.last_name))
);

update public.adult_team_players
set display_order = 1
where team_id = 'hommes-equipe-2'
  and lower(trim(first_name)) = 'marc'
  and lower(trim(last_name)) = 'lasserre';
