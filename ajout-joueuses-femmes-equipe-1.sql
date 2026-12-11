-- Mise à jour de l'équipe Femmes - Équipe 1
-- Capitaine : Laëtitia Ducout
-- Championnat : Division 1 - Poule A
-- Script réexécutable sans créer de doublons.

UPDATE public.adult_teams
SET captain = 'Laëtitia Ducout',
    championship = 'Division 1 - Poule A'
WHERE id = 'femmes-equipe-1';

WITH joueuses(display_order, first_name, last_name) AS (
  VALUES
    (1, 'Laëtitia', 'Ducout'),
    (2, 'Jessica', 'Laboube'),
    (3, 'Isabelle', 'Ducout'),
    (4, 'Margaux', 'Ducout'),
    (5, 'Christelle', 'Agasse'),
    (6, 'Isabelle', 'Roques'),
    (7, 'Ninon', 'Lacoste'),
    (8, 'Cynthia', 'Roosen')
)
INSERT INTO public.adult_team_players (team_id, first_name, last_name, display_order)
SELECT 'femmes-equipe-1', j.first_name, j.last_name, j.display_order
FROM joueuses j
WHERE NOT EXISTS (
  SELECT 1
  FROM public.adult_team_players p
  WHERE p.team_id = 'femmes-equipe-1'
    AND lower(trim(p.first_name)) = lower(trim(j.first_name))
    AND lower(trim(p.last_name)) = lower(trim(j.last_name))
);

WITH joueuses(display_order, first_name, last_name) AS (
  VALUES
    (1, 'Laëtitia', 'Ducout'),
    (2, 'Jessica', 'Laboube'),
    (3, 'Isabelle', 'Ducout'),
    (4, 'Margaux', 'Ducout'),
    (5, 'Christelle', 'Agasse'),
    (6, 'Isabelle', 'Roques'),
    (7, 'Ninon', 'Lacoste'),
    (8, 'Cynthia', 'Roosen')
)
UPDATE public.adult_team_players p
SET display_order = j.display_order
FROM joueuses j
WHERE p.team_id = 'femmes-equipe-1'
  AND lower(trim(p.first_name)) = lower(trim(j.first_name))
  AND lower(trim(p.last_name)) = lower(trim(j.last_name));
