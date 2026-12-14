-- LEROC — Gestion autonome des motifs de contact
-- À exécuter une seule fois dans Supabase > SQL Editor.
create table if not exists public.club_contact_reasons (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  label text not null,
  display_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists club_contact_reasons_order_idx
  on public.club_contact_reasons (display_order, label);

alter table public.club_contact_reasons enable row level security;
grant select on public.club_contact_reasons to anon, authenticated;
grant insert, update, delete on public.club_contact_reasons to authenticated;

drop policy if exists "Contact reasons follow administration access" on public.club_contact_reasons;
create policy "Contact reasons follow administration access"
on public.club_contact_reasons for select to anon, authenticated
using (
  exists (
    select 1 from public.site_access_settings s
    where s.section_key = 'administration-club'
      and (
        s.access_level = 'public'
        or (s.access_level = 'members' and auth.uid() is not null and public.is_leroc_approved_member())
        or (s.access_level = 'admins' and auth.uid() is not null and public.is_leroc_admin())
      )
  )
);

drop policy if exists "Admins manage contact reasons" on public.club_contact_reasons;
create policy "Admins manage contact reasons"
on public.club_contact_reasons for all to authenticated
using (public.is_leroc_admin())
with check (public.is_leroc_admin());

insert into public.club_contact_reasons (slug,label,display_order,is_active)
values
 ('licences-cotisations','Licences et cotisations',1,true),
 ('animations','Animations',2,true),
 ('ecole-tennis','École de tennis',3,true),
 ('partenariats','Partenariats',4,true),
 ('questions-generales','Questions générales',5,true)
on conflict (slug) do nothing;

comment on table public.club_contact_reasons is
  'Motifs de contact configurables par les administrateurs du LEROC.';
