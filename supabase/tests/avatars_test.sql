-- Test del bucket "avatars" (foto del profilo).
--
-- Gira dentro una transazione annullata (begin ... rollback).
-- A e B sono nella stessa casa, C è in un'altra casa.

begin;

insert into auth.users (id, instance_id, aud, role, email) values
  ('00000000-0000-0000-0000-00000000000a', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-a@example.com'),
  ('00000000-0000-0000-0000-00000000000b', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-b@example.com'),
  ('00000000-0000-0000-0000-00000000000c', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-c@example.com');

set local role authenticated;

-- A crea la casa, B ci entra con il codice, C crea un'altra casa.
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';
select set_config('test.codice_a', (public.create_home('Casa Rossi')).codice_invito, true);

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';
select public.join_home(current_setting('test.codice_a'));

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000c","role":"authenticated"}';
select public.create_home('Casa Bianchi');

-- ===== Utente A =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';

-- Caso 1: A carica la foto nella sua cartella → ok.
insert into storage.objects (bucket_id, name)
values ('avatars', '00000000-0000-0000-0000-00000000000a/avatar.jpg');

-- Caso 2: A carica nella cartella di B → bloccato dalla RLS.
do $$
begin
  insert into storage.objects (bucket_id, name)
  values ('avatars', '00000000-0000-0000-0000-00000000000b/avatar.jpg');
  raise exception 'FAIL 2: A ha caricato nella cartella di B';
exception when insufficient_privilege then
  null;
end $$;

-- Caso 7: nella propria cartella si accetta solo avatar.<jpg|png|webp>.
insert into storage.objects (bucket_id, name) values
  ('avatars', '00000000-0000-0000-0000-00000000000a/avatar.png'),
  ('avatars', '00000000-0000-0000-0000-00000000000a/avatar.webp');

do $$
begin
  insert into storage.objects (bucket_id, name)
  values ('avatars', '00000000-0000-0000-0000-00000000000a/film.mp4');
  raise exception 'FAIL 7: A ha caricato un file con un nome qualsiasi';
exception when insufficient_privilege then
  null;
end $$;

do $$
begin
  insert into storage.objects (bucket_id, name)
  values ('avatars', '00000000-0000-0000-0000-00000000000a/sotto/avatar.jpg');
  raise exception 'FAIL 7: A ha caricato in una sottocartella';
exception when insufficient_privilege then
  null;
end $$;

-- Caso 3: A sostituisce la sua foto (update, serve all'upsert) → 1 riga.
do $$
declare
  n int;
begin
  update storage.objects set metadata = '{"mimetype":"image/jpeg"}'
  where bucket_id = 'avatars' and name = '00000000-0000-0000-0000-00000000000a/avatar.jpg';
  get diagnostics n = row_count;
  if n <> 1 then
    raise exception 'FAIL 3: A non riesce ad aggiornare la sua foto';
  end if;
end $$;

-- ===== Utente B (stessa casa di A) =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';

-- Caso 4: B vede la foto di A, ma non può modificarla.
do $$
declare
  n int;
begin
  if not exists (select 1 from storage.objects
                 where bucket_id = 'avatars' and name = '00000000-0000-0000-0000-00000000000a/avatar.jpg') then
    raise exception 'FAIL 4: B non vede la foto di A';
  end if;
  update storage.objects set metadata = '{}'
  where bucket_id = 'avatars' and name = '00000000-0000-0000-0000-00000000000a/avatar.jpg';
  get diagnostics n = row_count;
  if n <> 0 then
    raise exception 'FAIL 4: B ha modificato la foto di A';
  end if;
end $$;

-- ===== Utente C (altra casa) =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000c","role":"authenticated"}';

-- Caso 5: C non vede la foto di A.
do $$
begin
  if exists (select 1 from storage.objects
             where bucket_id = 'avatars' and name = '00000000-0000-0000-0000-00000000000a/avatar.jpg') then
    raise exception 'FAIL 5: C vede la foto di A';
  end if;
end $$;

reset role;

-- Caso 6: il bucket è privato, con limite di 5 MB e solo immagini.
do $$
begin
  if not exists (select 1 from storage.buckets
                 where id = 'avatars'
                   and public = false
                   and file_size_limit = 5242880
                   and allowed_mime_types @> array['image/jpeg', 'image/png', 'image/webp']
                   and cardinality(allowed_mime_types) = 3) then
    raise exception 'FAIL 6: configurazione del bucket avatars sbagliata';
  end if;
end $$;

select 'OK' as risultato;

rollback;
