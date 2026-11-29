-- Test degli allegati: tabella attachments, RLS, vincoli e bucket "allegati".
--
-- Gira dentro una transazione annullata (begin ... rollback).
-- A e B sono nella stessa casa, C è in un'altra casa.

begin;

insert into auth.users (id, instance_id, aud, role, email) values
  ('00000000-0000-0000-0000-00000000000a', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-a@example.com'),
  ('00000000-0000-0000-0000-00000000000b', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-b@example.com'),
  ('00000000-0000-0000-0000-00000000000c', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-c@example.com');

set local role authenticated;

-- ===== Preparazione =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';
do $$
declare
  h public.homes;
  t public.tasks;
  s public.expenses;
begin
  select * into h from public.create_home('Casa Rossi');
  perform set_config('test.codice_a', h.codice_invito, true);
  perform set_config('test.casa_a', h.id::text, true);
  insert into public.tasks (titolo) values ('Riparare il rubinetto') returning * into t;
  perform set_config('test.attivita_a', t.id::text, true);
  insert into public.expenses (home_id, titolo, importo, categoria, scadenza)
  values (h.id, 'Idraulico', 120, 'manutenzione', date '2026-12-05')
  returning * into s;
  perform set_config('test.spesa_a', s.id::text, true);
end $$;

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';
select 1 from public.join_home(current_setting('test.codice_a'));

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000c","role":"authenticated"}';
do $$
declare
  h public.homes;
begin
  select * into h from public.create_home('Casa Bianchi');
  perform set_config('test.casa_c', h.id::text, true);
end $$;

-- Gli id degli allegati usati nel test.
select set_config('test.all_1', '11111111-1111-4111-8111-111111111111', true);
select set_config('test.all_2', '22222222-2222-4222-8222-222222222222', true);

-- ===== Utente A =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';

-- Caso 1: A registra l'allegato e carica il file con lo stesso percorso.
insert into public.attachments (id, attivita_id, path, nome_file, tipo_mime, dimensione)
values (current_setting('test.all_1')::uuid, current_setting('test.attivita_a')::uuid,
        current_setting('test.casa_a') || '/' || current_setting('test.all_1') || '.jpg',
        'fattura.jpg', 'image/jpeg', 1000);

insert into storage.objects (bucket_id, name)
values ('allegati', current_setting('test.casa_a') || '/' || current_setting('test.all_1') || '.jpg');

-- Caso 2: file fuori dalla cartella della casa o con un nome non ammesso.
do $$
declare
  nome text;
begin
  foreach nome in array array[
    current_setting('test.casa_c') || '/' || current_setting('test.all_2') || '.jpg',
    current_setting('test.casa_a') || '/foto.jpg',
    current_setting('test.casa_a') || '/x/' || current_setting('test.all_2') || '.jpg',
    current_setting('test.casa_a') || '/' || current_setting('test.all_2') || '.exe'
  ] loop
    begin
      insert into storage.objects (bucket_id, name) values ('allegati', nome);
      raise exception 'FAIL 2: accettato il file %', nome;
    exception when insufficient_privilege then
      null;
    end;
  end loop;
end $$;

-- Casi 3, 4, 5: vincoli della riga.
do $$
declare
  casa text := current_setting('test.casa_a');
  id2 text := current_setting('test.all_2');
  percorso text := casa || '/' || id2 || '.pdf';
begin
  -- 3: tutte e due i proprietari, oppure nessuno.
  begin
    insert into public.attachments (id, spesa_id, attivita_id, path, nome_file, tipo_mime, dimensione)
    values (id2::uuid, current_setting('test.spesa_a')::uuid, current_setting('test.attivita_a')::uuid,
            percorso, 'x.pdf', 'application/pdf', 10);
    raise exception 'FAIL 3: due proprietari accettati';
  exception when check_violation then null;
  end;
  begin
    insert into public.attachments (id, path, nome_file, tipo_mime, dimensione)
    values (id2::uuid, percorso, 'x.pdf', 'application/pdf', 10);
    raise exception 'FAIL 3: nessun proprietario accettato';
  exception when check_violation then null;
  end;
  -- 4: percorso che non corrisponde a casa e id.
  begin
    insert into public.attachments (id, attivita_id, path, nome_file, tipo_mime, dimensione)
    values (id2::uuid, current_setting('test.attivita_a')::uuid,
            casa || '/' || current_setting('test.all_1') || '-bis.pdf', 'x.pdf', 'application/pdf', 10);
    raise exception 'FAIL 4: percorso sbagliato accettato';
  exception when check_violation then null;
  end;
  -- 5: troppo grande o tipo non ammesso.
  begin
    insert into public.attachments (id, attivita_id, path, nome_file, tipo_mime, dimensione)
    values (id2::uuid, current_setting('test.attivita_a')::uuid, percorso, 'x.pdf', 'application/pdf', 10485761);
    raise exception 'FAIL 5: file di 10 MB + 1 accettato';
  exception when check_violation then null;
  end;
  begin
    insert into public.attachments (id, attivita_id, path, nome_file, tipo_mime, dimensione)
    values (id2::uuid, current_setting('test.attivita_a')::uuid, percorso, 'x.heic', 'image/heic', 10);
    raise exception 'FAIL 5: image/heic accettato';
  exception when check_violation then null;
  end;
end $$;

-- Caso 9a: un allegato della spesa di A.
insert into public.attachments (id, spesa_id, path, nome_file, tipo_mime, dimensione)
values (current_setting('test.all_2')::uuid, current_setting('test.spesa_a')::uuid,
        current_setting('test.casa_a') || '/' || current_setting('test.all_2') || '.pdf',
        'ricevuta.pdf', 'application/pdf', 2000);

-- ===== Utente C (altra casa) =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000c","role":"authenticated"}';

-- Caso 7: C non vede righe né file di A e non può cancellarli né aggiungerne.
do $$
declare
  n int;
begin
  if exists (select 1 from public.attachments where id = current_setting('test.all_1')::uuid) then
    raise exception 'FAIL 7: C vede la riga di A';
  end if;
  if exists (select 1 from storage.objects where bucket_id = 'allegati'
             and name like current_setting('test.casa_a') || '/%') then
    raise exception 'FAIL 7: C vede il file di A';
  end if;
  delete from public.attachments where id = current_setting('test.all_1')::uuid;
  get diagnostics n = row_count;
  if n <> 0 then
    raise exception 'FAIL 7: C ha cancellato la riga di A';
  end if;
end $$;

do $$
declare
  id3 text := '33333333-3333-4333-8333-333333333333';
begin
  insert into public.attachments (id, home_id, attivita_id, path, nome_file, tipo_mime, dimensione)
  values (id3::uuid, current_setting('test.casa_c')::uuid, current_setting('test.attivita_a')::uuid,
          current_setting('test.casa_c') || '/' || id3 || '.pdf', 'x.pdf', 'application/pdf', 10);
  raise exception 'FAIL 7: C ha allegato un file all''attività di A';
exception when insufficient_privilege then
  null;
end $$;

do $$
declare
  id3 text := '33333333-3333-4333-8333-333333333333';
begin
  insert into public.attachments (id, home_id, attivita_id, path, nome_file, tipo_mime, dimensione)
  values (id3::uuid, current_setting('test.casa_a')::uuid, current_setting('test.attivita_a')::uuid,
          current_setting('test.casa_a') || '/' || id3 || '.pdf', 'x.pdf', 'application/pdf', 10);
  raise exception 'FAIL 7: C ha inserito una riga nella casa di A';
exception when insufficient_privilege then
  null;
end $$;

-- ===== Utente B (stessa casa di A) =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';

-- Caso 6: B vede riga e file di A e li cancella. Supabase blocca il delete
-- diretto su storage.objects: nel test lo si permette per provare la policy.
set local storage.allow_delete_query = 'true';
do $$
declare
  n int;
  percorso text := current_setting('test.casa_a') || '/' || current_setting('test.all_1') || '.jpg';
begin
  if not exists (select 1 from storage.objects where bucket_id = 'allegati' and name = percorso) then
    raise exception 'FAIL 6: B non vede il file di A';
  end if;
  delete from storage.objects where bucket_id = 'allegati' and name = percorso;
  get diagnostics n = row_count;
  if n <> 1 then
    raise exception 'FAIL 6: B non riesce a cancellare il file';
  end if;
  delete from public.attachments where id = current_setting('test.all_1')::uuid;
  get diagnostics n = row_count;
  if n <> 1 then
    raise exception 'FAIL 6: B non riesce a cancellare la riga';
  end if;
end $$;

-- ===== Utente A =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';

-- Caso 8: un nuovo allegato dell'attività sparisce con l'attività.
do $$
declare
  id4 text := '44444444-4444-4444-8444-444444444444';
begin
  insert into public.attachments (id, attivita_id, path, nome_file, tipo_mime, dimensione)
  values (id4::uuid, current_setting('test.attivita_a')::uuid,
          current_setting('test.casa_a') || '/' || id4 || '.png', 'foto.png', 'image/png', 10);
  delete from public.tasks where id = current_setting('test.attivita_a')::uuid;
  if exists (select 1 from public.attachments where id = id4::uuid) then
    raise exception 'FAIL 8: l''allegato è rimasto dopo l''eliminazione dell''attività';
  end if;
end $$;

-- Caso 9b: l'allegato della spesa sparisce con la spesa.
do $$
begin
  delete from public.expenses where id = current_setting('test.spesa_a')::uuid;
  if exists (select 1 from public.attachments where id = current_setting('test.all_2')::uuid) then
    raise exception 'FAIL 9: l''allegato è rimasto dopo l''eliminazione della spesa';
  end if;
end $$;

reset role;

-- Caso 10: il bucket è privato, 10 MB, solo i 4 tipi.
do $$
begin
  if not exists (select 1 from storage.buckets
                 where id = 'allegati'
                   and public = false
                   and file_size_limit = 10485760
                   and allowed_mime_types @> array['image/jpeg', 'image/png', 'image/webp', 'application/pdf']
                   and cardinality(allowed_mime_types) = 4) then
    raise exception 'FAIL 10: configurazione del bucket allegati sbagliata';
  end if;
end $$;

select 'OK' as risultato;

rollback;
