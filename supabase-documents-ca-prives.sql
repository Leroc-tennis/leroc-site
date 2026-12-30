-- LEROC — Espace privé des documents du conseil d’administration
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Le bucket est privé : aucune URL publique ne permet de lire les fichiers.

create or replace function public.is_leroc_ca()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.status = 'approved' and p.role in ('ca', 'admin')
  );
$$;
grant execute on function public.is_leroc_ca() to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('leroc-ca-prive', 'leroc-ca-prive', false, 20971520, array['application/pdf'])
on conflict (id) do update set public = false, file_size_limit = 20971520,
  allowed_mime_types = array['application/pdf'];

drop policy if exists "LEROC CA can read confidential documents" on storage.objects;
create policy "LEROC CA can read confidential documents"
on storage.objects for select to authenticated
using (bucket_id = 'leroc-ca-prive' and public.is_leroc_ca());

drop policy if exists "LEROC admins can add confidential documents" on storage.objects;
create policy "LEROC admins can add confidential documents"
on storage.objects for insert to authenticated
with check (bucket_id = 'leroc-ca-prive' and public.is_leroc_admin());

drop policy if exists "LEROC admins can delete confidential documents" on storage.objects;
create policy "LEROC admins can delete confidential documents"
on storage.objects for delete to authenticated
using (bucket_id = 'leroc-ca-prive' and public.is_leroc_admin());
