-- Ajout de Gabriel Godin aux classements LEROC
-- Seul le classement de décembre 2026 est renseigné.
-- Septembre, octobre et novembre restent vides pour ce joueur.
-- Script réexécutable.

begin;

insert into public.ranking_players
  (first_name, last_initial, birth_year, gender, age_category, display_order, is_active)
select 'Gabriel', 'G', 2016, 'homme', 'Jeunes',
       coalesce((select max(display_order) + 1 from public.ranking_players), 1),
       true
where not exists (
  select 1
  from public.ranking_players
  where lower(first_name) = lower('Gabriel')
    and birth_year = 2016
    and gender = 'homme'
);

update public.ranking_players
set last_initial = 'G',
    age_category = 'Jeunes',
    is_active = true,
    updated_at = now()
where lower(first_name) = lower('Gabriel')
  and birth_year = 2016
  and gender = 'homme';

insert into public.ranking_monthly_results
  (player_id, season_start_year, month_number, ranking)
select id, 2026, 4, '40/2'
from public.ranking_players
where lower(first_name) = lower('Gabriel')
  and birth_year = 2016
  and gender = 'homme'
on conflict (player_id, season_start_year, month_number)
do update
set ranking = excluded.ranking,
    updated_at = now();

commit;
