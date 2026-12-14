-- LEROC — Ajout des motifs et interlocuteurs pour les contacts
alter table public.club_directory_entries
  add column if not exists contact_reason text;

comment on column public.club_directory_entries.contact_reason is
  'Motif de contact : licences-cotisations, animations, ecole-tennis, partenariats ou questions-generales.';
