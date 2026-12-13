-- Autoriser les PDF dans le stockage LEROC, sans retirer les formats photo déjà utilisés.
update storage.buckets
set
  allowed_mime_types = array[
    'image/jpeg',
    'image/png',
    'image/webp',
    'application/pdf'
  ],
  file_size_limit = 20971520
where id = 'leroc-equipes';

-- Vérification : cette requête doit afficher le bucket leroc-equipes,
-- les quatre types autorisés et une limite de 20 Mo.
select id, name, file_size_limit, allowed_mime_types
from storage.buckets
where id = 'leroc-equipes';
