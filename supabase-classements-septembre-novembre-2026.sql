-- Reporte les classements de décembre 2026 sur septembre, octobre et novembre 2026
-- Pour les 58 joueurs déjà présents dans ranking_monthly_results.
-- Les valeurs de décembre restent inchangées. Script réexécutable.

begin;

insert into public.ranking_monthly_results
  (player_id, season_start_year, month_number, ranking)
select
  dec.player_id,
  dec.season_start_year,
  months.month_number,
  dec.ranking
from public.ranking_monthly_results dec
cross join (values (1), (2), (3)) as months(month_number)
where dec.season_start_year = 2026
  and dec.month_number = 4
on conflict (player_id, season_start_year, month_number)
do update
set ranking = excluded.ranking,
    updated_at = now();

commit;
