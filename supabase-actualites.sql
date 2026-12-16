-- Actualités du LEROC : affiches, animations et archives
-- À exécuter une seule fois dans Supabase > SQL Editor.

create table if not exists public.club_news (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  event_date date not null,
  description text,
  image_url text not null,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.club_news enable row level security;

drop policy if exists "Public can read published club news" on public.club_news;
create policy "Public can read published club news"
on public.club_news for select
to anon, authenticated
using (is_published = true);

drop policy if exists "Admins can manage club news" on public.club_news;
create policy "Admins can manage club news"
on public.club_news for all
to authenticated
using (public.is_leroc_admin())
with check (public.is_leroc_admin());

create index if not exists club_news_event_date_idx
on public.club_news (event_date desc);
