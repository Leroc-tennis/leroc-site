-- LEROC — Statistiques anonymisées de fréquentation
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Les pages ne stockent ni adresse IP, ni nom, ni adresse e-mail.
create table if not exists public.site_analytics_page_views (
  id bigint generated always as identity primary key,
  visit_id uuid not null,
  user_id uuid references auth.users(id) on delete set null,
  visitor_type text not null check (visitor_type in ('visitor','member','admin')),
  page_path text not null,
  visit_date date not null default (timezone('Europe/Paris', now())::date),
  viewed_at timestamptz not null default now()
);
create index if not exists site_analytics_viewed_at_idx on public.site_analytics_page_views(viewed_at);
create index if not exists site_analytics_visit_id_idx on public.site_analytics_page_views(visit_id);
create index if not exists site_analytics_user_date_idx on public.site_analytics_page_views(user_id,visit_date);

create table if not exists public.site_analytics_settings (
  id boolean primary key default true check (id = true),
  reset_at timestamptz not null default now()
);
insert into public.site_analytics_settings(id,reset_at)
values(true,now()) on conflict(id) do nothing;

alter table public.site_analytics_page_views enable row level security;
alter table public.site_analytics_settings enable row level security;
revoke all on public.site_analytics_page_views from anon, authenticated;
revoke all on public.site_analytics_settings from anon, authenticated;
grant select on public.site_analytics_page_views to authenticated;
grant select on public.site_analytics_settings to authenticated;

drop policy if exists "Admins read site analytics" on public.site_analytics_page_views;
create policy "Admins read site analytics"
on public.site_analytics_page_views for select to authenticated
using (public.is_leroc_admin());

drop policy if exists "Admins read analytics settings" on public.site_analytics_settings;
create policy "Admins read analytics settings"
on public.site_analytics_settings for select to authenticated
using (public.is_leroc_admin());

-- Les consultations des administrateurs ne doivent pas alimenter les statistiques de fréquentation.
-- Nettoyage des anciennes lignes administrateur enregistrées pendant les tests.
delete from public.site_analytics_page_views where visitor_type = 'admin';

create or replace function public.record_leroc_page_view(p_visit_id uuid, p_page_path text)
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_user_id uuid := auth.uid();
  v_type text := 'visitor';
  v_visit_id uuid := p_visit_id;
  v_path text := left(regexp_replace(coalesce(p_page_path,'/'), '[^a-zA-Z0-9_./-]', '', 'g'), 180);
begin
  if v_user_id is not null then
    select coalesce((
      select case
        when status = 'approved' and role = 'admin' then 'admin'
        when status = 'approved' then 'member'
        else 'visitor'
      end
      from public.profiles where id = v_user_id
    ), 'visitor') into v_type;

    -- Pour les administrateurs, conserver une seule visite quotidienne.
    -- La page technique est neutre : elle ne sera pas utilisée pour les horaires/pages populaires.
    if v_type = 'admin' then
      if exists (
        select 1 from public.site_analytics_page_views
        where user_id = v_user_id and visitor_type = 'admin'
          and visit_date = timezone('Europe/Paris', now())::date
      ) then
        return;
      end if;
      v_path := '/admin-visit';
    end if;
  end if;

  insert into public.site_analytics_page_views(visit_id,user_id,visitor_type,page_path,visit_date)
  values(v_visit_id,v_user_id,v_type,coalesce(nullif(v_path,''),'/'),timezone('Europe/Paris',now())::date);
end;
$$;

revoke all on function public.record_leroc_page_view(uuid,text) from public;
grant execute on function public.record_leroc_page_view(uuid,text) to anon, authenticated;

create or replace function public.reset_leroc_site_analytics()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_leroc_admin() then
    raise exception 'Accès réservé aux administrateurs du LEROC.';
  end if;
  delete from public.site_analytics_page_views;
  update public.site_analytics_settings set reset_at = now() where id = true;
end;
$$;
revoke all on function public.reset_leroc_site_analytics() from public;
grant execute on function public.reset_leroc_site_analytics() to authenticated;
