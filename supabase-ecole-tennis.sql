-- Gestion du contenu de la rubrique Plus > École de tennis
-- À exécuter une seule fois dans Supabase > SQL Editor.

create table if not exists public.school_page_content (
  id text primary key default 'main' check (id = 'main'),
  content jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.school_page_content enable row level security;

drop policy if exists "Public can read school page content" on public.school_page_content;
create policy "Public can read school page content"
on public.school_page_content for select
to anon, authenticated
using (true);

drop policy if exists "Admins can manage school page content" on public.school_page_content;
create policy "Admins can manage school page content"
on public.school_page_content for all
to authenticated
using (public.is_leroc_admin())
with check (public.is_leroc_admin());

insert into public.school_page_content (id, content)
values ('main', jsonb_build_object(
  'intro', 'Galaxie Tennis est le programme de la Fédération Française de Tennis destiné aux jeunes enfants. Le principe est simple : adapter progressivement le terrain, la balle et le matériel aux capacités de l’enfant pour lui permettre de jouer et de réussir dès ses premières séances.',
  'campaign_text', 'La Fédération Française de Tennis met à disposition des clubs la campagne officielle de rentrée 2026-2027, avec ses visuels « en civil » et « super-héros », ainsi que des supports de communication personnalisables.',
  'campaign_url', 'https://monkitcomm.fft.fr/campagne-rentree/',
  'campaign_label', 'Consulter la campagne officielle Galaxie Tennis sur Mon Kit Com FFT ↗',
  'article_url', 'https://www.fft.fr/actualites/campagne-rentree-galaxie-tennis-enfants-tennis-nouveau',
  'levels_intro', 'Le parcours comporte cinq niveaux. Chaque couleur correspond à des conditions de jeu adaptées. L’enfant découvre peu à peu des terrains plus grands et des balles qui se rapprochent du tennis traditionnel.',
  'level_white', 'Premiers jeux et premières oppositions dans un espace très réduit, avec du matériel adapté.',
  'level_purple', 'Découverte des échanges sur un petit terrain avec une balle adaptée.',
  'level_red', 'Le jeu se développe sur un terrain d’environ 12 mètres avec une balle rouge souple.',
  'level_orange', 'Le terrain s’agrandit, autour de 18 mètres, et les échanges deviennent plus construits.',
  'level_green', 'L’enfant se rapproche des conditions du court traditionnel et de la balle verte.',
  'progress_note', 'La couleur n’est pas une récompense liée uniquement à l’âge. L’âge donne des repères, mais les capacités et les progrès de chaque enfant comptent aussi. C’est l’enseignant qui accompagne cette progression et adapte le niveau de jeu.',
  'meetings_intro', 'Les enfants apprennent progressivement à jouer des points et des matchs, dans un cadre adapté à leur niveau. Ces premières expériences permettent de découvrir les règles, le comptage des points, le respect de l’adversaire et le plaisir de jouer ensemble.',
  'meeting_club', 'Des situations de match sont proposées pendant les séances ou lors d’animations.',
  'meeting_events', 'Plusieurs enfants se retrouvent pour jouer des matchs courts et participer à des ateliers, dans une ambiance conviviale.',
  'meeting_tournaments', 'Selon le niveau et les règles de l’organisation, les enfants peuvent ensuite participer à des compétitions adaptées, notamment sur terrain orange ou vert.',
  'meetings_note', 'Les modalités (durée, comptage des points, format des matchs et organisation) peuvent varier selon la couleur, le type de rencontre et les consignes du comité ou de l’organisateur.',
  'parents_intro', 'Le plus important est d’encourager l’enfant à jouer, à essayer et à prendre du plaisir. Une rencontre est avant tout une occasion d’apprendre. Gagner ou perdre compte moins que les progrès, l’envie de rejouer et le respect des autres joueurs.',
  'parent_tip_1', 'Encourager sans mettre de pression sur le résultat.',
  'parent_tip_2', 'Laisser l’enfant apprendre à compter les points et à gérer le match avec l’aide de l’encadrement.',
  'parent_tip_3', 'Échanger avec l’enseignant si vous avez une question sur le niveau ou les rencontres proposées.',
  'parents_pdf_intro', 'Pour approfondir le sujet, retrouvez le document de la Fédération Française de Tennis consacré à l’accompagnement des enfants par leurs parents :',
  'parents_pdf_url', 'https://www.liguehautsdefrancetennis.fr/app/uploads/2025/02/FF24-173_FEiDEiRAL_PPT_Galaxie_Tennis_DTN_Role_Parents_V6-1-1_compressed-1.pdf',
  'parents_pdf_label', 'Savoir accompagner son enfant au sein de l’univers tennis (PDF) ↗',
  'family_intro', 'Le club relaie les rendez-vous Galaxie proposés aux jeunes. Les calendriers et documents utiles pour les jeunes joueurs sont regroupés dans cette rubrique. Les dates et modalités précises sont celles indiquées sur chaque document ou communiquées par l’encadrement.',
  'league_url', 'https://nouvelle-aquitaine.fft.fr/optimisation-galaxie-tennis',
  'committee_url', 'https://landes.fft.fr/actualites/plateaux-rouges',
  'calendar_intro', 'Retrouvez les calendriers des plateaux et tournois jeunes pour la saison 2026-2027. Chaque document peut être consulté ou téléchargé.',
  'calendar_red_url', '',
  'calendar_orange_url', '',
  'calendar_green_url', ''
))
on conflict (id) do nothing;
