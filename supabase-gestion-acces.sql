-- LEROC — Paramètres centralisés des accès au site
-- À exécuter une seule fois dans Supabase > SQL Editor.

create table if not exists public.site_access_settings (
  section_key text primary key,
  label text not null,
  access_level text not null default 'members'
    check (access_level in ('public', 'members', 'admins')),
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id)
);

alter table public.site_access_settings enable row level security;

-- Les niveaux d'accès ne sont pas des données confidentielles.
-- Leur lecture publique permettra aux pages du site d'appliquer les règles.
revoke all on public.site_access_settings from anon;
revoke all on public.site_access_settings from authenticated;
grant select on public.site_access_settings to anon, authenticated;
grant insert, update, delete on public.site_access_settings to authenticated;

drop policy if exists "Access settings are readable by everyone" on public.site_access_settings;
create policy "Access settings are readable by everyone"
  on public.site_access_settings for select
  using (true);

drop policy if exists "Only LEROC admins can insert access settings" on public.site_access_settings;
create policy "Only LEROC admins can insert access settings"
  on public.site_access_settings for insert
  to authenticated
  with check (public.is_leroc_admin());

drop policy if exists "Only LEROC admins can update access settings" on public.site_access_settings;
create policy "Only LEROC admins can update access settings"
  on public.site_access_settings for update
  to authenticated
  using (public.is_leroc_admin())
  with check (public.is_leroc_admin());

drop policy if exists "Only LEROC admins can delete access settings" on public.site_access_settings;
create policy "Only LEROC admins can delete access settings"
  on public.site_access_settings for delete
  to authenticated
  using (public.is_leroc_admin());

insert into public.site_access_settings (section_key, label, access_level) values
  ('accueil', 'Accueil', 'public'),
  ('le-club', 'Le club — page de présentation des rubriques', 'public'),
  ('presentation', 'Présentation du club', 'public'),
  ('installations', 'Nos installations', 'public'),
  ('administration-club', 'Administration du club', 'members'),
  ('enseignants-dirigeants', 'Nos enseignants et dirigeants', 'members'),
  ('competitions', 'Compétitions', 'members'),
  ('competitions-adultes', 'Équipes adultes', 'members'),
  ('competitions-jeunes', 'Équipes jeunes', 'members'),
  ('competitions-resultats', 'Résultats', 'members'),
  ('competitions-tournois', 'Tournois', 'members'),
  ('competitions-classements', 'Classements', 'members'),
  ('actualites', 'Actualités', 'public'),
  ('partenaires', 'Partenaires', 'public'),
  ('plus', 'Plus — page de présentation des services', 'members'),
  ('boutique', 'Boutique', 'members'),
  ('calendrier', 'Calendrier', 'members'),
  ('actu-tennis', 'L’actu du tennis', 'members'),
  ('acces-horaires', 'Accès et horaires', 'members'),
  ('galerie-photos', 'Galerie photos', 'members'),
  ('documents-utiles', 'Documents utiles', 'members'),
  ('liens-utiles', 'Liens utiles', 'members'),
  ('espace-adherents', 'Espace adhérents — connexion et inscription', 'public'),
  ('administration', 'Administration — gestion des comptes et des accès', 'admins')
on conflict (section_key) do nothing;
