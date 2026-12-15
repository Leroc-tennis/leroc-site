-- Import initial des classements LEROC — décembre 2026
-- 61 fiches issues des informations transmises par le club.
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
  (1, 'Christelle', 'A', 1986, 'femme', Adultes, '30'),
  (2, 'Loïc', null, 1987, 'homme', Adultes, '30/3'),
  (3, 'Noélie', null, 2018, 'femme', Jeunes, '9 - 40'),
  (4, 'Christelle', 'A', 1979, 'femme', Adultes, 'NC'),
  (5, 'Antoine', null, 1996, 'homme', Adultes, '15/4'),
  (6, 'Bernard', null, 1960, 'homme', Adultes, 'ND'),
  (7, 'Clément', null, 1994, 'homme', Adultes, '30/4'),
  (8, 'Pierre', null, 1999, 'homme', Adultes, '15/4'),
  (9, 'Guillaume', null, 1980, 'homme', Adultes, '30/5'),
  (10, 'Ugo', null, 2010, 'homme', Jeunes, '30/1'),
  (11, 'Zoé', null, 2014, 'femme', Jeunes, '40'),
  (12, 'Louise-Marie', null, 2016, 'femme', Jeunes, '40/2'),
  (13, 'Bénédicte', null, 1976, 'femme', Adultes, '30/4'),
  (14, 'Matthieu', null, 2000, 'homme', Adultes, '30/2'),
  (15, 'Marley', null, 2019, 'homme', Jeunes, '8 - NC (2020)'),
  (16, 'Candice', null, 2005, 'femme', Adultes, '30/3'),
  (17, 'Olivier', null, 1975, 'homme', Adultes, '30/2'),
  (18, 'Manuel', 'H', 1992, 'homme', Adultes, '30/3'),
  (19, 'Céline', null, 1988, 'femme', Adultes, '30/5'),
  (20, 'Alain', null, 1958, 'homme', Adultes, '40'),
  (21, 'Gérard', 'C', 1945, 'homme', Adultes, '40'),
  (22, 'Ludovic', null, 1990, 'homme', Adultes, '15/4'),
  (23, 'Camille', null, 1985, 'femme', Adultes, '40'),
  (24, 'Didier', null, 1959, 'homme', Adultes, '40'),
  (25, 'Étienne', null, 2014, 'homme', Jeunes, '40'),
  (26, 'Eliot', null, 2003, 'homme', Adultes, '15/3'),
  (27, 'Isabelle', 'D', 1968, 'femme', Adultes, '15/4'),
  (28, 'Laetitia', 'D', 1992, 'femme', Adultes, '15/3'),
  (29, 'Laure', null, 1985, 'femme', Adultes, '30/2'),
  (30, 'Margaux', null, 2000, 'femme', Adultes, '30'),
  (31, 'Thierry', null, 1965, 'homme', Adultes, '15/5'),
  (32, 'Élodie', null, 1994, 'femme', Adultes, '30/4'),
  (33, 'Benjamin', null, 1982, 'homme', Adultes, '30/3'),
  (34, 'Sylvain', null, 1978, 'homme', Adultes, '30/2'),
  (35, 'Sébastien', null, 1975, 'homme', Adultes, '40'),
  (36, 'Julien', null, 1976, 'homme', Adultes, '40'),
  (37, 'Didier', 'H', 1960, 'homme', Adultes, '30/1'),
  (38, 'Jessica', null, 1995, 'femme', Adultes, '15/4'),
  (39, 'Fabrice', null, 1979, 'homme', Adultes, '15/5'),
  (40, 'Laetitia', 'L', 1979, 'femme', Adultes, '40'),
  (41, 'Line', null, 2014, 'femme', Jeunes, '40'),
  (42, 'Ninon', null, 2012, 'femme', Jeunes, '30/2'),
  (43, 'Marc', null, 1979, 'homme', Adultes, '30/1'),
  (44, 'Stéphane', null, 1982, 'homme', Adultes, '30/2'),
  (45, 'Arnaud', null, 1976, 'homme', Adultes, '30'),
  (46, 'Célia', null, 2005, 'homme', Adultes, '30/2'),
  (47, 'Timothée', null, 2008, 'homme', Adultes, '40'),
  (48, 'Valentin', null, 2008, 'homme', Adultes, '30'),
  (49, 'Guy', null, 1952, 'homme', Adultes, '40'),
  (50, 'Jean-François', null, 1950, 'homme', Adultes, '40'),
  (51, 'Gérard', 'N', 1952, 'homme', Adultes, '40'),
  (52, 'Justine', null, 1993, 'femme', Adultes, '40'),
  (53, 'Maïté', null, 1957, 'femme', Adultes, '40'),
  (54, 'Jeff', null, 1980, 'homme', Adultes, '30'),
  (55, 'Mathilde', null, 1982, 'femme', Adultes, '30/5'),
  (56, 'Milo', null, 2015, 'homme', Jeunes, '30/2'),
  (57, 'Cynthia', null, 1976, 'femme', Adultes, '30/3'),
  (58, 'Isabelle', 'R', 1954, 'femme', Adultes, '30/1'),
  (59, 'Ethan', null, 2012, 'homme', Jeunes, '30/4'),
  (60, 'Emmanuel', null, 1968, 'homme', Adultes, '30'),
  (61, 'Florence', null, 1981, 'femme', Adultes, '30/3');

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
