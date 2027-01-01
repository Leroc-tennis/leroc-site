-- Gestion des partenaires du LEROC
-- À exécuter une seule fois dans Supabase > SQL Editor.

create table if not exists public.club_partners (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  activity text,
  description text,
  website text,
  facebook_url text,
  logo_url text,
  sort_order integer not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
 );

alter table public.club_partners add column if not exists facebook_url text;
alter table public.club_partners enable row level security;

drop policy if exists "Public can read published club partners" on public.club_partners;
create policy "Public can read published club partners"
on public.club_partners for select
to anon, authenticated
using (is_published = true);

drop policy if exists "Admins can manage club partners" on public.club_partners;
create policy "Admins can manage club partners"
on public.club_partners for all
to authenticated
using (public.is_leroc_admin())
with check (public.is_leroc_admin());

create index if not exists club_partners_order_idx
on public.club_partners (sort_order, name);
