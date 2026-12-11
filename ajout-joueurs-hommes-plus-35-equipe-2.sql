-- LEROC — Composition de l'équipe Hommes +35 ans – Équipe 2
-- Ajoute les joueurs sans créer de doublons et enregistre le capitaine.

update public.adult_teams
set captain = 'Guillaume Bataille',
    updated_at = now()
where id = 'hommes-plus-35-equipe-2';

insert into public.adult_team_players (team_id, first_name, last_name, display_order)
select 'hommes-plus-35-equipe-2', v.first_name, v.last_name, v.display_order
from (values
  ('Guillaume', 'Bataille', 1),
  ('Olivier', 'Bouthier', 2),
  ('Stephane', 'Lasserre', 3),
  ('Loïc', 'Agasse', 4),
  ('Benjamin', 'Fournié', 5),
  ('Manuel', 'Brunet', 6),
  ('Julien', 'Gombert', 7),
  ('Guy', 'Muller', 8)
) as v(first_name, last_name, display_order)
where not exists (
  select 1
  from public.adult_team_players p
  where p.team_id = 'hommes-plus-35-equipe-2'
    and lower(trim(p.first_name)) = lower(trim(v.first_name))
    and lower(trim(p.last_name)) = lower(trim(v.last_name))
);

update public.adult_team_players
set display_order = case
  when lower(trim(first_name)) = 'guillaume' and lower(trim(last_name)) = 'bataille' then 1
  when lower(trim(first_name)) = 'olivier' and lower(trim(last_name)) = 'bouthier' then 2
  when lower(trim(first_name)) = 'stephane' and lower(trim(last_name)) = 'lasserre' then 3
  when lower(trim(first_name)) = 'loïc' and lower(trim(last_name)) = 'agasse' then 4
  when lower(trim(first_name)) = 'benjamin' and lower(trim(last_name)) = 'fournié' then 5
  when lower(trim(first_name)) = 'manuel' and lower(trim(last_name)) = 'brunet' then 6
  when lower(trim(first_name)) = 'julien' and lower(trim(last_name)) = 'gombert' then 7
  when lower(trim(first_name)) = 'guy' and lower(trim(last_name)) = 'muller' then 8
end
where team_id = 'hommes-plus-35-equipe-2'
  and (
    (lower(trim(first_name)) = 'guillaume' and lower(trim(last_name)) = 'bataille')
    or (lower(trim(first_name)) = 'olivier' and lower(trim(last_name)) = 'bouthier')
    or (lower(trim(first_name)) = 'stephane' and lower(trim(last_name)) = 'lasserre')
    or (lower(trim(first_name)) = 'loïc' and lower(trim(last_name)) = 'agasse')
    or (lower(trim(first_name)) = 'benjamin' and lower(trim(last_name)) = 'fournié')
    or (lower(trim(first_name)) = 'manuel' and lower(trim(last_name)) = 'brunet')
    or (lower(trim(first_name)) = 'julien' and lower(trim(last_name)) = 'gombert')
    or (lower(trim(first_name)) = 'guy' and lower(trim(last_name)) = 'muller')
  );
