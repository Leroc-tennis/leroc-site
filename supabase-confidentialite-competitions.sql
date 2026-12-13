-- LEROC — Retrait exclusif des noms de famille dans les compétitions
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Les prénoms des joueurs et capitaines sont conservés.
-- Les équipes, catégories, compositions et photos sont conservées.
-- Les champs de saisie des noms de famille restent disponibles dans l'administration.

update public.adult_teams
set captain = case
  when captain is null or trim(captain) = '' then null
  else split_part(trim(captain), ' ', 1)
end,
updated_at = now();

update public.adult_team_players
set last_name = '';

update public.youth_teams
set captain = case
  when captain is null or trim(captain) = '' then null
  else split_part(trim(captain), ' ', 1)
end,
updated_at = now();

update public.youth_team_players
set last_name = '';
