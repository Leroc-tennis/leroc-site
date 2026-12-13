-- LEROC — Calendrier des événements
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- La consultation suit le réglage de la rubrique "Calendrier".
-- Seuls les administrateurs validés peuvent créer, modifier ou supprimer les événements.

create table if not exists public.calendar_events (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) > 0),
  description text,
  event_date date not null,
  start_time time,
  end_time time,
  location text,
  category text,
  is_published boolean not null default true,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists calendar_events_date_idx
  on public.calendar_events (event_date, start_time);

alter table public.calendar_events enable row level security;

grant select on public.calendar_events to anon, authenticated;
grant insert, update, delete on public.calendar_events to authenticated;

drop policy if exists "Published calendar events follow site access" on public.calendar_events;
create policy "Published calendar events follow site access"
on public.calendar_events for select to anon, authenticated
using (
  is_published = true
  and exists (
    select 1 from public.site_access_settings s
    where s.section_key = 'calendrier'
      and (
        s.access_level = 'public'
        or (s.access_level = 'members' and auth.uid() is not null and public.is_leroc_approved_member())
        or (s.access_level = 'admins' and auth.uid() is not null and public.is_leroc_admin())
      )
  )
);

drop policy if exists "Admins manage calendar events" on public.calendar_events;
create policy "Admins manage calendar events"
on public.calendar_events for all to authenticated
using (public.is_leroc_admin())
with check (public.is_leroc_admin());
