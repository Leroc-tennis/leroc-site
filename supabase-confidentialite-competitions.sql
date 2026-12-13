-- LEROC — Retrait des noms des joueurs et capitaines pour confidentialité
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Les équipes, catégories, joueurs (emplacements), photos et champs de saisie sont conservés.
-- Les noms et prénoms déjà renseignés sont vidés ; les capitaines sont effacés.

update public.adult_teams set captain = null, updated_at = now();
update public.adult_team_players set first_name = '', last_name = '';
update public.youth_teams set captain = null, updated_at = now();
update public.youth_team_players set first_name = '', last_name = '';
