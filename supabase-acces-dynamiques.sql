-- LEROC — Appliquer réellement les niveaux d'accès au contenu privé.
-- À exécuter dans Supabase > SQL Editor après supabase-gestion-acces.sql.
-- Cette règle protège les contenus de private_content côté base de données.

grant select on public.private_content to anon, authenticated;

-- Retirer les anciennes règles SELECT afin qu'elles ne se cumulent pas
-- avec la nouvelle règle pilotée par site_access_settings.
do $$
declare
  p record;
begin
  for p in
    select policyname
    from pg_policies
    where schemaname = 'public'
      and tablename = 'private_content'
      and cmd = 'SELECT'
  loop
    execute format('drop policy if exists %I on public.private_content', p.policyname);
  end loop;
end
$$;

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
            s.access_level = 'admins'
            and auth.uid() is not null
            and public.is_leroc_admin()
          )
        )
    )
  );

-- Les droits d'écriture restent réservés aux administrateurs via les règles existantes.
