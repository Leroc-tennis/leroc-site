-- LEROC — Composition de l'équipe Hommes – Équipe 1
-- Enregistre le championnat, le capitaine et les joueurs sans doublons.

update public.adult_teams
set captain = 'Ludovic Chambres',
    championship = 'Division 1 – Poule A',
    updated_at = now()
where id = 'hommes-equipe-1';

insert into public.adult_team_players (team_id, first_name, last_name, display_order)
select 'hommes-equipe-1', v.first_name, v.last_name, v.display_order
from (values
  ('Eliot', 'Ducout', 1),
  ('Ludovic', 'Chambres', 2),
  ('Pierre', 'Badet', 3),
  ('Antoine', 'Badet', 4)
) as v(first_name, last_name, display_order)
where not exists (
  select 1
  from public.adult_team_players p
  where p.team_id = 'hommes-equipe-1'
    and lower(trim(p.first_name)) = lower(trim(v.first_name))
    and lower(trim(p.last_name)) = lower(trim(v.last_name))
);

update public.adult_team_players
set display_order = case
  when lower(trim(first_name)) = 'eliot' and lower(trim(last_name)) = 'ducout' then 1
  when lower(trim(first_name)) = 'ludovic' and lower(trim(last_name)) = 'chambres' then 2
  when lower(trim(first_name)) = 'pierre' and lower(trim(last_name)) = 'badet' then 3
  when lower(trim(first_name)) = 'antoine' and lower(trim(last_name)) = 'badet' then 4
end
where team_id = 'hommes-equipe-1'
  and (
    (lower(trim(first_name)) = 'eliot' and lower(trim(last_name)) = 'ducout')
    or (lower(trim(first_name)) = 'ludovic' and lower(trim(last_name)) = 'chambres')
    or (lower(trim(first_name)) = 'pierre' and lower(trim(last_name)) = 'badet')
    or (lower(trim(first_name)) = 'antoine' and lower(trim(last_name)) = 'badet')
  );
