-- Mise à jour de l'équipe Femmes - Équipe 2
-- Capitaine : Laure Ducout
-- Championnat : Division 4 - Poule B
-- Script réexécutable sans créer de doublons.

UPDATE public.adult_teams
SET captain = 'Laure Ducout',
    championship = 'Division 4 - Poule B'
WHERE id = 'femmes-equipe-2';

WITH joueuses(display_order, first_name, last_name) AS (
  VALUES
    (1, 'Laure', 'Ducout'),
    (2, 'Florence', 'Zarfdjan'),
    (3, 'Candice', 'Bouthier'),
    (4, 'Bénédicte', 'Bernard'),
    (5, 'Céline', 'Cazy'),
    (6, 'Mathilde', 'Papin'),
    (7, 'Laëtitia', 'Lacoste')
)
INSERT INTO public.adult_team_players (team_id, first_name, last_name, display_order)
SELECT 'femmes-equipe-2', j.first_name, j.last_name, j.display_order
FROM joueuses j
WHERE NOT EXISTS (
  SELECT 1
  FROM public.adult_team_players p
  WHERE p.team_id = 'femmes-equipe-2'
    AND lower(trim(p.first_name)) = lower(trim(j.first_name))
    AND lower(trim(p.last_name)) = lower(trim(j.last_name))
);

WITH joueuses(display_order, first_name, last_name) AS (
  VALUES
    (1, 'Laure', 'Ducout'),
    (2, 'Florence', 'Zarfdjan'),
    (3, 'Candice', 'Bouthier'),
    (4, 'Bénédicte', 'Bernard'),
    (5, 'Céline', 'Cazy'),
    (6, 'Mathilde', 'Papin'),
    (7, 'Laëtitia', 'Lacoste')
)
UPDATE public.adult_team_players p
SET display_order = j.display_order
FROM joueuses j
WHERE p.team_id = 'femmes-equipe-2'
  AND lower(trim(p.first_name)) = lower(trim(j.first_name))
  AND lower(trim(p.last_name)) = lower(trim(j.last_name));
