-- LEROC — Gestion de l’administration du club
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Les pages publiques lisent les données selon le réglage d'accès "administration-club".
-- Seuls les administrateurs validés peuvent ajouter, modifier ou supprimer les entrées.

create table if not exists public.club_directory_entries (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  section_type text not null check (section_type in ('bureau','commission','conseil','contact')),
  title text not null,
  role text,
  name text,
  members text[] not null default '{}',
  contact_type text,
  contact_value text,
  display_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists club_directory_entries_section_idx
  on public.club_directory_entries (section_type, display_order);

alter table public.club_directory_entries enable row level security;

grant select on public.club_directory_entries to anon, authenticated;
grant insert, update, delete on public.club_directory_entries to authenticated;

drop policy if exists "Club directory follows administration access" on public.club_directory_entries;
create policy "Club directory follows administration access"
on public.club_directory_entries for select to anon, authenticated
using (
  is_active = true
  and exists (
    select 1 from public.site_access_settings s
    where s.section_key = 'administration-club'
      and (
        s.access_level = 'public'
        or (s.access_level = 'members' and auth.uid() is not null and public.is_leroc_approved_member())
        or (s.access_level = 'admins' and auth.uid() is not null and public.is_leroc_admin())
      )
  )
);

drop policy if exists "Admins manage club directory" on public.club_directory_entries;
create policy "Admins manage club directory"
on public.club_directory_entries for all to authenticated
using (public.is_leroc_admin())
with check (public.is_leroc_admin());

-- Données actuelles du LEROC. Les lignes déjà présentes ne sont pas écrasées
-- si le script est relancé ultérieurement après des modifications dans l'interface.

insert into public.club_directory_entries
(slug, section_type, title, role, name, members, display_order)
values
('bureau-president','bureau','Président','Président','Thierry Ducout','{}',1),
('bureau-vice-president','bureau','Vice-président','Vice-président','À désigner prochainement','{}',2),
('bureau-secretaire','bureau','Secrétaire','Secrétaire','Mathilde Papin','{}',3),
('bureau-secretaire-adjointe','bureau','Secrétaire adjointe','Secrétaire adjointe','Isabelle Ducout','{}',4),
('bureau-tresoriere','bureau','Trésorière','Trésorière','Cynthia Roosen','{}',5),
('bureau-tresoriere-adjointe','bureau','Trésorière adjointe','Trésorière adjointe','Florence Zarfdjan','{}',6),

('commission-ecole-tennis','commission','École de tennis','Pilotée par','Jeff',array['Eliot','Isabelle D.','Laetitia L.','Laetitia D.','Mathilde'],1),
('commission-competitions-adultes','commission','Compétitions adultes','Pilotée par','Thierry',array['Isabelle D.','Guy'],2),
('commission-animation','commission','Animation','Pilotée par','Ludovic',array['Eliot','Candice','Jeff'],3),
('commission-tournoi','commission','Tournoi','Pilotée par','Laetitia L. et Cynthia',array['Christelle','Laetitia D.','Mathilde','Élodie','Benjamin','Arnaud','Gérard','Maïté'],4),
('commission-installations','commission','Installations','Pilotée par','Thierry',array['Fabrice','Gérard'],5),
('commission-communication','commission','Communication','Pilotée par','Mathilde',array['Thierry','Élodie','Gérard','Florence'],6),
('commission-ados','commission','Ados','Pilotée par','Jeff et Eliot','{}',7),

('conseil-arnaud','conseil','Arnaud',null,'Arnaud','{}',1),
('conseil-benjamin','conseil','Benjamin',null,'Benjamin','{}',2),
('conseil-bernard','conseil','Bernard',null,'Bernard','{}',3),
('conseil-candice','conseil','Candice',null,'Candice','{}',4),
('conseil-cynthia','conseil','Cynthia',null,'Cynthia','{}',5),
('conseil-christelle','conseil','Christelle',null,'Christelle','{}',6),
('conseil-elliot','conseil','Elliot',null,'Elliot','{}',7),
('conseil-elodie','conseil','Élodie',null,'Élodie','{}',8),
('conseil-fabrice','conseil','Fabrice',null,'Fabrice','{}',9),
('conseil-florence','conseil','Florence',null,'Florence','{}',10),
('conseil-gerard','conseil','Gérard',null,'Gérard','{}',11),
('conseil-guy','conseil','Guy',null,'Guy','{}',12),
('conseil-isabelle-d','conseil','Isabelle D',null,'Isabelle D','{}',13),
('conseil-jeff','conseil','Jeff',null,'Jeff','{}',14),
('conseil-laetitia-d','conseil','Laetitia D',null,'Laetitia D','{}',15),
('conseil-laetitia-l','conseil','Laetitia L',null,'Laetitia L','{}',16),
('conseil-laure','conseil','Laure',null,'Laure','{}',17),
('conseil-ludovic','conseil','Ludovic',null,'Ludovic','{}',18),
('conseil-maite','conseil','Maïté',null,'Maïté','{}',19),
('conseil-mathieu','conseil','Mathieu',null,'Mathieu','{}',20),
('conseil-mathilde','conseil','Mathilde',null,'Mathilde','{}',21),
('conseil-margaux-s','conseil','Margaux S',null,'Margaux S','{}',22),
('conseil-thierry','conseil','Thierry',null,'Thierry','{}',23),
('conseil-sylvain','conseil','Sylvain',null,'Sylvain','{}',24)
on conflict (slug) do nothing;
