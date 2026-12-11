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
  ('Marc', 'Lasserre', 1),
  ('Thierry', 'Ducout', 2),
  ('Fabrice', 'Lacoste', 3),
  ('Jeff', 'Papin', 4),
  ('Emmanuel', 'Saunier', 5),
  ('Arnaud', 'Lecourt', 6),
  ('Ugo', 'Bellegarde', 7),
  ('Sylvain', 'Gauthier', 8)
) as v(first_name, last_name, display_order)
where not exists (
  select 1
  from public.adult_team_players p
  where p.team_id = 'hommes-equipe-2'
    and lower(trim(p.first_name)) = lower(trim(v.first_name))
    and lower(trim(p.last_name)) = lower(trim(v.last_name))
);

update public.adult_team_players
set display_order = case
  when lower(trim(first_name)) = 'marc' and lower(trim(last_name)) = 'lasserre' then 1
  when lower(trim(first_name)) = 'thierry' and lower(trim(last_name)) = 'ducout' then 2
  when lower(trim(first_name)) = 'fabrice' and lower(trim(last_name)) = 'lacoste' then 3
  when lower(trim(first_name)) = 'jeff' and lower(trim(last_name)) = 'papin' then 4
  when lower(trim(first_name)) = 'emmanuel' and lower(trim(last_name)) = 'saunier' then 5
  when lower(trim(first_name)) = 'arnaud' and lower(trim(last_name)) = 'lecourt' then 6
  when lower(trim(first_name)) = 'ugo' and lower(trim(last_name)) = 'bellegarde' then 7
  when lower(trim(first_name)) = 'sylvain' and lower(trim(last_name)) = 'gauthier' then 8
end
where team_id = 'hommes-equipe-2'
  and (
    (lower(trim(first_name)) = 'marc' and lower(trim(last_name)) = 'lasserre')
    or (lower(trim(first_name)) = 'thierry' and lower(trim(last_name)) = 'ducout')
    or (lower(trim(first_name)) = 'fabrice' and lower(trim(last_name)) = 'lacoste')
    or (lower(trim(first_name)) = 'jeff' and lower(trim(last_name)) = 'papin')
    or (lower(trim(first_name)) = 'emmanuel' and lower(trim(last_name)) = 'saunier')
    or (lower(trim(first_name)) = 'arnaud' and lower(trim(last_name)) = 'lecourt')
    or (lower(trim(first_name)) = 'ugo' and lower(trim(last_name)) = 'bellegarde')
    or (lower(trim(first_name)) = 'sylvain' and lower(trim(last_name)) = 'gauthier')
  );
