-- LEROC — Ajout des catégories jeunes 15/18 ans
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Ces catégories restent affichées mais sans capitaine ni joueurs cette saison.

insert into public.youth_teams (id, category, name, captain, note, display_order) values
  ('jeunes-15-18-garcons', '15/18 ans garçons', '15/18 ans garçons', null, 'Non engagée cette saison : manque d’effectifs', 7),
  ('jeunes-15-18-filles', '15/18 ans filles', '15/18 ans filles', null, 'Non engagée cette saison : manque d’effectifs', 8)
on conflict (id) do update set
  category = excluded.category,
  name = excluded.name,
  captain = excluded.captain,
  note = excluded.note,
  display_order = excluded.display_order;
