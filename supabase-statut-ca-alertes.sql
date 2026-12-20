-- LEROC — Statut CA et accès réservés au conseil d'administration
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Cette migration conserve les rôles existants (member/admin) et ajoute ca.

-- 1. Autoriser les trois rôles dans les profils.
do $$
declare c record;
begin
  for c in
    select conname
    from pg_constraint
    where conrelid = 'public.profiles'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) ilike '%role%'
  loop
    execute format('alter table public.profiles drop constraint %I', c.conname);
  end loop;
end $$;

alter table public.profiles alter column role set default 'member';
alter table public.profiles
  add constraint profiles_role_check check (role in ('member','ca','admin'));

-- L'interface peut modifier le rôle ; les règles RLS existantes continuent
-- de limiter les lignes modifiables aux administrateurs autorisés.
grant update (role) on public.profiles to authenticated;

-- 2. Ajouter le niveau d'accès CA aux rubriques du site.
do $$
declare c record;
begin
  for c in
    select conname
    from pg_constraint
    where conrelid = 'public.site_access_settings'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) ilike '%access_level%'
  loop
    execute format('alter table public.site_access_settings drop constraint %I', c.conname);
  end loop;
end $$;

alter table public.site_access_settings
  add constraint site_access_settings_access_level_check
  check (access_level in ('public','members','ca','admins'));

-- 3. Fonction de vérification CA (les administrateurs ont aussi accès aux pages CA).
create or replace function public.is_leroc_ca()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.status = 'approved'
      and p.role in ('ca','admin')
  );
$$;

grant execute on function public.is_leroc_ca() to authenticated;

-- 4. Les contenus privés suivent aussi le niveau CA.
drop policy if exists "Private content follows LEROC section access settings" on public.private_content;
create policy "Private content follows LEROC section access settings"
  on public.private_content
  for select
  to anon, authenticated
  using (
    exists (
      select 1
      from public.site_access_settings s
      where s.section_key = private_content.section_key
        and (
          s.access_level = 'public'
          or (
            s.access_level = 'members'
            and auth.uid() is not null
            and public.is_leroc_approved_member()
          )
          or (
            s.access_level = 'ca'
            and auth.uid() is not null
            and public.is_leroc_ca()
          )
          or (
            s.access_level = 'admins'
            and auth.uid() is not null
            and public.is_leroc_admin()
          )
        )
    )
  );

-- 5. Appliquer le même niveau CA aux fiches de l'administration du club.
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
        or (s.access_level = 'ca' and auth.uid() is not null and public.is_leroc_ca())
        or (s.access_level = 'admins' and auth.uid() is not null and public.is_leroc_admin())
      )
  )
);

-- Les règles RLS de gestion des profils et des fiches du club ne sont pas élargies.
