-- LEROC — Ajout des joueurs de l'équipe Hommes +60 ans
-- Script idempotent : les joueurs déjà présents avec le même prénom et nom ne sont pas ajoutés une seconde fois.

insert into public.adult_team_players (team_id, first_name, last_name, display_order)
select 'hommes-plus-60', v.first_name, v.last_name, v.display_order
from (values
  ('Didier', 'Henoux', 1),
  ('Guy', 'Muller', 2),
  ('Jean-François', 'Murgis', 3),
  ('Gérard', 'Negui', 4)
) as v(first_name, last_name, display_order)
where not exists (
  select 1
  from public.adult_team_players p
  where p.team_id = 'hommes-plus-60'
    and lower(trim(p.first_name)) = lower(trim(v.first_name))
    and lower(trim(p.last_name)) = lower(trim(v.last_name))
);
