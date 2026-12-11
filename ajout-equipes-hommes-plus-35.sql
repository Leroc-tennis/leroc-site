-- LEROC — Hommes +35 ans : équipe 1 et création de l'équipe 2
-- Script réexécutable : il ne crée pas de doublons et conserve toujours le même ordre.

-- Renommer l'équipe existante en équipe 1 et enregistrer son capitaine.
update public.adult_teams
set name = '+35 ans — Équipe 1',
    captain = 'Arnaud Lecourt',
    updated_at = now()
where id = 'hommes-plus-35';

-- Créer l'équipe 2, vide pour le moment.
insert into public.adult_teams (id, category, name, display_order)
values ('hommes-plus-35-equipe-2', 'Hommes', '+35 ans — Équipe 2', 3)
on conflict (id) do update
set name = excluded.name,
    category = excluded.category,
    updated_at = now();

-- Fixer l'ordre de toutes les équipes masculines (sans décalage cumulatif).
update public.adult_teams
set display_order = case id
    when 'hommes-plus-60' then 1
    when 'hommes-plus-35' then 2
    when 'hommes-plus-35-equipe-2' then 3
    when 'hommes-equipe-1' then 4
    when 'hommes-equipe-2' then 5
    when 'hommes-equipe-3' then 6
end,
updated_at = now()
where id in (
    'hommes-plus-60',
    'hommes-plus-35',
    'hommes-plus-35-equipe-2',
    'hommes-equipe-1',
    'hommes-equipe-2',
    'hommes-equipe-3'
);

-- Ajouter les joueurs de l'équipe 1 sans doublons.
insert into public.adult_team_players (team_id, first_name, last_name, display_order)
select 'hommes-plus-35', v.first_name, v.last_name, v.display_order
from (values
  ('Arnaud', 'Lecourt', 1),
  ('Ludovic', 'Chambres', 2),
  ('Thierry', 'Ducout', 3),
  ('Jeff', 'Papin', 4),
  ('Emmanuel', 'Saunier', 5),
  ('Fabrice', 'Lacoste', 6),
  ('Didier', 'Henoux', 7),
  ('Marc', 'Lasserre', 8)
) as v(first_name, last_name, display_order)
where not exists (
  select 1
  from public.adult_team_players p
  where p.team_id = 'hommes-plus-35'
    and lower(trim(p.first_name)) = lower(trim(v.first_name))
    and lower(trim(p.last_name)) = lower(trim(v.last_name))
);

-- Garantir l'ordre demandé, y compris si certains joueurs existaient déjà.
update public.adult_team_players
set display_order = case
  when lower(trim(first_name)) = 'arnaud' and lower(trim(last_name)) = 'lecourt' then 1
  when lower(trim(first_name)) = 'ludovic' and lower(trim(last_name)) = 'chambres' then 2
  when lower(trim(first_name)) = 'thierry' and lower(trim(last_name)) = 'ducout' then 3
  when lower(trim(first_name)) = 'jeff' and lower(trim(last_name)) = 'papin' then 4
  when lower(trim(first_name)) = 'emmanuel' and lower(trim(last_name)) = 'saunier' then 5
  when lower(trim(first_name)) = 'fabrice' and lower(trim(last_name)) = 'lacoste' then 6
  when lower(trim(first_name)) = 'didier' and lower(trim(last_name)) = 'henoux' then 7
  when lower(trim(first_name)) = 'marc' and lower(trim(last_name)) = 'lasserre' then 8
end
where team_id = 'hommes-plus-35'
  and (
    (lower(trim(first_name)) = 'arnaud' and lower(trim(last_name)) = 'lecourt')
    or (lower(trim(first_name)) = 'ludovic' and lower(trim(last_name)) = 'chambres')
    or (lower(trim(first_name)) = 'thierry' and lower(trim(last_name)) = 'ducout')
    or (lower(trim(first_name)) = 'jeff' and lower(trim(last_name)) = 'papin')
    or (lower(trim(first_name)) = 'emmanuel' and lower(trim(last_name)) = 'saunier')
    or (lower(trim(first_name)) = 'fabrice' and lower(trim(last_name)) = 'lacoste')
    or (lower(trim(first_name)) = 'didier' and lower(trim(last_name)) = 'henoux')
    or (lower(trim(first_name)) = 'marc' and lower(trim(last_name)) = 'lasserre')
  );
