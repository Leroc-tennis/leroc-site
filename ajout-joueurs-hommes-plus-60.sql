-- LEROC — Ajout des joueurs de l'équipe Hommes +60 ans
-- Thierry Ducout reste en première position.
-- Les quatre nouveaux joueurs sont ajoutés ensuite, sans doublon.

update public.adult_team_players
set display_order = 1
where team_id = 'hommes-plus-60'
  and lower(trim(first_name)) = 'thierry'
  and lower(trim(last_name)) = 'ducout';

insert into public.adult_team_players (team_id, first_name, last_name, display_order)
select 'hommes-plus-60', v.first_name, v.last_name, v.display_order
from (values
  ('Didier', 'Henoux', 2),
  ('Guy', 'Muller', 3),
  ('Jean-François', 'Murgis', 4),
  ('Gérard', 'Negui', 5)
) as v(first_name, last_name, display_order)
where not exists (
  select 1
  from public.adult_team_players p
  where p.team_id = 'hommes-plus-60'
    and lower(trim(p.first_name)) = lower(trim(v.first_name))
    and lower(trim(p.last_name)) = lower(trim(v.last_name))
);

update public.adult_team_players
set display_order = case
  when lower(trim(first_name)) = 'didier' and lower(trim(last_name)) = 'henoux' then 2
  when lower(trim(first_name)) = 'guy' and lower(trim(last_name)) = 'muller' then 3
  when lower(trim(first_name)) = 'jean-françois' and lower(trim(last_name)) = 'murgis' then 4
  when lower(trim(first_name)) = 'gérard' and lower(trim(last_name)) = 'negui' then 5
end
where team_id = 'hommes-plus-60'
  and (
    (lower(trim(first_name)) = 'didier' and lower(trim(last_name)) = 'henoux')
    or (lower(trim(first_name)) = 'guy' and lower(trim(last_name)) = 'muller')
    or (lower(trim(first_name)) = 'jean-françois' and lower(trim(last_name)) = 'murgis')
    or (lower(trim(first_name)) = 'gérard' and lower(trim(last_name)) = 'negui')
  );
