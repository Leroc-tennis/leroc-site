-- LEROC — Ajout de la gestion des enseignants et bénévoles
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Cette migration conserve les entrées déjà présentes dans le répertoire du club.

alter table public.club_directory_entries
  drop constraint if exists club_directory_entries_section_type_check;

alter table public.club_directory_entries
  add constraint club_directory_entries_section_type_check
  check (section_type in ('bureau','commission','conseil','contact','enseignant'));

insert into public.club_directory_entries
(slug, section_type, title, name, display_order, is_active)
values
('enseignant-jeremie-braida','enseignant','Diplôme d’État','Jérémie Braïda',1,true),
('enseignant-eliot-ducout','enseignant','CQP','Eliot Ducout',2,true),
('benevoles-isa-thierry','enseignant','Bénévoles','Isa et Thierry',3,true)
on conflict (slug) do nothing;
