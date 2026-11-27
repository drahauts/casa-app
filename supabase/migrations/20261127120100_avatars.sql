-- Fase 2 – Foto del profilo: bucket privato "avatars".
--
-- Ogni utente ha una cartella con il suo id: <user_id>/avatar.<jpg|png|webp>.
-- Si carica e si sostituisce solo nella propria cartella; si vedono le foto
-- proprie e quelle dei membri della stessa casa. Le foto si mostrano con URL
-- firmati, perché il bucket non è pubblico.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars',
  'avatars',
  false,
  5242880, -- 5 MB
  array['image/jpeg', 'image/png', 'image/webp']
);

-- L'upsert (sostituire la foto) ha bisogno di insert, select e update insieme.

create policy "avatars: carico solo nella mia cartella"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

create policy "avatars: sostituisco solo la mia foto"
on storage.objects for update
to authenticated
using (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = (select auth.uid())::text
)
with check (
  bucket_id = 'avatars'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

create policy "avatars: vedo la mia foto e quelle della mia casa"
on storage.objects for select
to authenticated
using (
  bucket_id = 'avatars'
  and (
    (storage.foldername(name))[1] = (select auth.uid())::text
    or (storage.foldername(name))[1] in (
      select user_id::text
      from public.home_members
      where home_id = (select private.my_home_id())
    )
  )
);
