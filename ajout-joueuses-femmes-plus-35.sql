-- Mise à jour de l'équipe Femmes +35 ans
-- Capitaine : Florence Zarfdjan
-- Championnat : Division 1 - Poule B
-- Script réexécutable sans créer de doublons.

UPDATE public.adult_teams
SET captain = 'Florence Zarfdjan',
    championship = 'Division 1 - Poule B'
WHERE id = 'femmes-plus-35';

WITH joueuses(display_order, first_name, last_name) AS (
  VALUES
    (1, 'Florence', 'Zarfdjan'),
    (2, 'Isabelle', 'Ducout'),
    (3, 'Christelle', 'Agasse'),
    (4, 'Isabelle', 'Roques'),
    (5, 'Laure', 'Ducout'),
    (6, 'Cynthia', 'Roosevelt'),
    (7, 'Celine', 'Cazy'),
    (8, 'Laëtitia', 'Lacoste')
)
INSERT INTO public.adult_team_players (team_id, first_name, last_name, display_order)
SELECT 'femmes-plus-35', j.first_name, j.last_name, j.display_order
FROM joueuses j
WHERE NOT EXISTS (
  SELECT 1
  FROM public.adult_team_players p
  WHERE p.team_id = 'femmes-plus-35'
    AND lower(trim(p.first_name)) = lower(trim(j.first_name))
    AND lower(trim(p.last_name)) = lower(trim(j.last_name))
);

WITH joueuses(display_order, first_name, last_name) AS (
  VALUES
    (1, 'Florence', 'Zarfdjan'),
    (2, 'Isabelle', 'Ducout'),
    (3, 'Christelle', 'Agasse'),
    (4, 'Isabelle', 'Roques'),
    (5, 'Laure', 'Ducout'),
    (6, 'Cynthia', 'Roosevelt'),
    (7, 'Celine', 'Cazy'),
    (8, 'Laëtitia', 'Lacoste')
)
UPDATE public.adult_team_players p
SET display_order = j.display_order
FROM joueuses j
WHERE p.team_id = 'femmes-plus-35'
  AND lower(trim(p.first_name)) = lower(trim(j.first_name))
  AND lower(trim(p.last_name)) = lower(trim(j.last_name));
