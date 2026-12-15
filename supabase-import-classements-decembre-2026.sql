-- Import initial des classements LEROC — décembre 2026
-- 58 fiches issues des informations transmises par le club.
-- Catégories simples : naissance 2009 ou après = Jeunes ; avant 2009 = Adultes.
-- Le classement est enregistré dans décembre de la saison 2026-2027.
-- Script réexécutable : met à jour les fiches correspondantes et le classement de décembre.

begin;

create temporary table leroc_ranking_import (
  import_order integer,
  first_name text,
  last_initial text,
  birth_year integer,
  gender text,
  age_category text,
  ranking text
) on commit drop;

insert into leroc_ranking_import values
  (1, 'Christelle', null, 1986, 'femme', 'Adultes', '30'),
  (2, 'Loïc', null, 1987, 'homme', 'Adultes', '30/3'),
  (3, 'Noélie', null, 2018, 'femme', 'Jeunes', '40'),
  (4, 'Antoine', null, 1996, 'homme', 'Adultes', '15/4'),
  (5, 'Clément', null, 1994, 'homme', 'Adultes', '30/4'),
  (6, 'Pierre', null, 1999, 'homme', 'Adultes', '15/4'),
  (7, 'Guillaume', null, 1980, 'homme', 'Adultes', '30/5'),
  (8, 'Ugo', null, 2010, 'homme', 'Jeunes', '30/1'),
  (9, 'Zoé', null, 2014, 'femme', 'Jeunes', '40'),
  (10, 'Louise-Marie', null, 2016, 'femme', 'Jeunes', '40/2'),
  (11, 'Bénédicte', null, 1976, 'femme', 'Adultes', '30/4'),
  (12, 'Matthieu', null, 2000, 'homme', 'Adultes', '30/2'),
  (13, 'Candice', null, 2005, 'femme', 'Adultes', '30/3'),
  (14, 'Olivier', null, 1975, 'homme', 'Adultes', '30/2'),
  (15, 'Manuel', null, 1992, 'homme', 'Adultes', '30/3'),
  (16, 'Céline', null, 1988, 'femme', 'Adultes', '30/5'),
  (17, 'Alain', null, 1958, 'homme', 'Adultes', '40'),
  (18, 'Gérard', 'C', 1945, 'homme', 'Adultes', '40'),
  (19, 'Ludovic', null, 1990, 'homme', 'Adultes', '15/4'),
  (20, 'Camille', null, 1985, 'femme', 'Adultes', '40'),
  (21, 'Didier', 'C', 1959, 'homme', 'Adultes', '40'),
  (22, 'Étienne', null, 2014, 'homme', 'Jeunes', '40'),
  (23, 'Eliot', null, 2003, 'homme', 'Adultes', '15/3'),
  (24, 'Isabelle', 'D', 1968, 'femme', 'Adultes', '15/4'),
  (25, 'Laetitia', 'D', 1992, 'femme', 'Adultes', '15/3'),
  (26, 'Laure', null, 1985, 'femme', 'Adultes', '30/2'),
  (27, 'Margaux', null, 2000, 'femme', 'Adultes', '30'),
  (28, 'Thierry', null, 1965, 'homme', 'Adultes', '15/5'),
  (29, 'Élodie', null, 1994, 'femme', 'Adultes', '30/4'),
  (30, 'Benjamin', null, 1982, 'homme', 'Adultes', '30/3'),
  (31, 'Sylvain', null, 1978, 'homme', 'Adultes', '30/2'),
  (32, 'Sébastien', null, 1975, 'homme', 'Adultes', '40'),
  (33, 'Julien', null, 1976, 'homme', 'Adultes', '40'),
  (34, 'Didier', 'H', 1960, 'homme', 'Adultes', '30/1'),
  (35, 'Jessica', null, 1995, 'femme', 'Adultes', '15/4'),
  (36, 'Fabrice', null, 1979, 'homme', 'Adultes', '15/5'),
  (37, 'Laetitia', 'L', 1979, 'femme', 'Adultes', '40'),
  (38, 'Line', null, 2014, 'femme', 'Jeunes', '40'),
  (39, 'Ninon', null, 2012, 'femme', 'Jeunes', '30/2'),
  (40, 'Marc', null, 1979, 'homme', 'Adultes', '30/1'),
  (41, 'Stéphane', null, 1982, 'homme', 'Adultes', '30/2'),
  (42, 'Arnaud', null, 1976, 'homme', 'Adultes', '30'),
  (43, 'Célia', null, 2005, 'homme', 'Adultes', '30/2'),
  (44, 'Timothée', null, 2008, 'homme', 'Adultes', '40'),
  (45, 'Valentin', null, 2008, 'homme', 'Adultes', '30'),
  (46, 'Guy', null, 1952, 'homme', 'Adultes', '40'),
  (47, 'Jean-François', null, 1950, 'homme', 'Adultes', '40'),
  (48, 'Gérard', 'N', 1952, 'homme', 'Adultes', '40'),
  (49, 'Justine', null, 1993, 'femme', 'Adultes', '40'),
  (50, 'Maïté', null, 1957, 'femme', 'Adultes', '40'),
  (51, 'Jeff', null, 1980, 'homme', 'Adultes', '30'),
  (52, 'Mathilde', null, 1982, 'femme', 'Adultes', '30/5'),
  (53, 'Milo', null, 2015, 'homme', 'Jeunes', '30/2'),
  (54, 'Cynthia', null, 1976, 'femme', 'Adultes', '30/3'),
  (55, 'Isabelle', 'R', 1954, 'femme', 'Adultes', '30/1'),
  (56, 'Ethan', null, 2012, 'homme', 'Jeunes', '30/4'),
  (57, 'Emmanuel', null, 1968, 'homme', 'Adultes', '30'),
  (58, 'Florence', null, 1981, 'femme', 'Adultes', '30/3');

-- Crée les joueurs absents. L'identification se fait par prénom, année de naissance et sexe.
insert into public.ranking_players
  (first_name, last_initial, birth_year, gender, age_category, display_order, is_active)
select i.first_name, i.last_initial, i.birth_year, i.gender, i.age_category, i.import_order, true
from leroc_ranking_import i
where not exists (
  select 1 from public.ranking_players p
  where lower(p.first_name)=lower(i.first_name)
    and p.birth_year=i.birth_year
    and p.gender=i.gender
);

-- Met à jour les fiches correspondantes sans écraser une initiale déjà renseignée par une valeur vide.
update public.ranking_players p
set last_initial=coalesce(i.last_initial,p.last_initial),
    age_category=i.age_category,
    is_active=true,
    updated_at=now()
from leroc_ranking_import i
where lower(p.first_name)=lower(i.first_name)
  and p.birth_year=i.birth_year
  and p.gender=i.gender;

-- Enregistre les classements dans décembre (mois 4 dans le calendrier sportif septembre-août).
insert into public.ranking_monthly_results
  (player_id, season_start_year, month_number, ranking)
select p.id, 2026, 4, i.ranking
from leroc_ranking_import i
join public.ranking_players p
  on lower(p.first_name)=lower(i.first_name)
 and p.birth_year=i.birth_year
 and p.gender=i.gender
on conflict (player_id, season_start_year, month_number)
do update set ranking=excluded.ranking, updated_at=now();

commit;
