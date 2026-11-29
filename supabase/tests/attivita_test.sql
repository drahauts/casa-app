-- Test delle attività: tabella tasks, RLS, trigger di fatta_da e
-- collegamento delle spese (expenses.attivita_id).
--
-- Gira dentro una transazione annullata (begin ... rollback).
-- A, B e D sono nella stessa casa, C è in un'altra casa.

begin;

insert into auth.users (id, instance_id, aud, role, email) values
  ('00000000-0000-0000-0000-00000000000a', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-a@example.com'),
  ('00000000-0000-0000-0000-00000000000b', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-b@example.com'),
  ('00000000-0000-0000-0000-00000000000c', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-c@example.com'),
  ('00000000-0000-0000-0000-00000000000d', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-d@example.com');

set local role authenticated;

-- ===== Preparazione: A crea la casa, B e D ci entrano, C crea la sua =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';
do $$
declare
  h public.homes;
begin
  select * into h from public.create_home('Casa Rossi');
  perform set_config('test.codice_a', h.codice_invito, true);
  perform set_config('test.casa_a', h.id::text, true);
end $$;

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';
select 1 from public.join_home(current_setting('test.codice_a'));

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000d","role":"authenticated"}';
select 1 from public.join_home(current_setting('test.codice_a'));

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000c","role":"authenticated"}';
do $$
declare
  h public.homes;
begin
  select * into h from public.create_home('Casa Bianchi');
  perform set_config('test.casa_c', h.id::text, true);
end $$;

-- ===== Utente A =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';

-- Caso 1: A inserisce un'attività senza home_id → la casa di A, creata da A.
do $$
declare
  t public.tasks;
begin
  insert into public.tasks (titolo, scadenza)
  values ('Riparare il rubinetto', date '2026-12-01')
  returning * into t;
  if t.home_id::text <> current_setting('test.casa_a') then
    raise exception 'FAIL 1: home_id = %', t.home_id;
  end if;
  if t.creata_da is distinct from auth.uid() or t.fatta_il is not null then
    raise exception 'FAIL 1: creata_da = %, fatta_il = %', t.creata_da, t.fatta_il;
  end if;
  perform set_config('test.attivita_a', t.id::text, true);
end $$;

-- ===== Utente B (stessa casa di A) =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';

-- Caso 2: B la vede e cambia il titolo.
do $$
declare
  n int;
begin
  update public.tasks set titolo = 'Riparare il rubinetto della cucina'
  where id = current_setting('test.attivita_a')::uuid;
  get diagnostics n = row_count;
  if n <> 1 then
    raise exception 'FAIL 2: B non riesce a modificare l''attività di A';
  end if;
end $$;

-- Caso 3: B la segna fatta → fatta_da = B. fatta_da non si scrive a mano
-- (non ha il permesso sulla colonna), lo imposta il trigger.
do $$
declare
  t public.tasks;
begin
  update public.tasks set fatta_il = now()
  where id = current_setting('test.attivita_a')::uuid
  returning * into t;
  if t.fatta_da is distinct from '00000000-0000-0000-0000-00000000000b'::uuid then
    raise exception 'FAIL 3: fatta_da = %', t.fatta_da;
  end if;
end $$;

do $$
begin
  update public.tasks set fatta_da = '00000000-0000-0000-0000-00000000000a'
  where id = current_setting('test.attivita_a')::uuid;
  raise exception 'FAIL 3: B ha scritto fatta_da a mano';
exception when insufficient_privilege then
  null;
end $$;

-- ===== Utente A =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';

-- Caso 4: A la riapre → fatta_da torna null.
do $$
declare
  t public.tasks;
begin
  update public.tasks set fatta_il = null
  where id = current_setting('test.attivita_a')::uuid
  returning * into t;
  if t.fatta_da is not null then
    raise exception 'FAIL 4: fatta_da = % dopo la riapertura', t.fatta_da;
  end if;
end $$;

-- Caso 7: titolo vuoto o troppo lungo, descrizione troppo lunga.
do $$
begin
  insert into public.tasks (titolo) values ('   ');
  raise exception 'FAIL 7: titolo vuoto accettato';
exception when check_violation then
  null;
end $$;

do $$
begin
  insert into public.tasks (titolo) values (repeat('a', 101));
  raise exception 'FAIL 7: titolo di 101 caratteri accettato';
exception when check_violation then
  null;
end $$;

do $$
begin
  insert into public.tasks (titolo, descrizione) values ('Ok', repeat('a', 1001));
  raise exception 'FAIL 7: descrizione di 1001 caratteri accettata';
exception when check_violation then
  null;
end $$;

-- Caso 8a: A crea una spesa collegata alla sua attività → ok.
do $$
declare
  s public.expenses;
begin
  insert into public.expenses (home_id, titolo, importo, categoria, scadenza, attivita_id)
  values (current_setting('test.casa_a')::uuid, 'Idraulico', 120, 'manutenzione',
          date '2026-12-05', current_setting('test.attivita_a')::uuid)
  returning * into s;
  perform set_config('test.spesa_a', s.id::text, true);
end $$;

-- ===== Utente C (altra casa) =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000c","role":"authenticated"}';

-- Caso 5: C non vede l'attività di A e non può modificarla né cancellarla.
do $$
declare
  n int;
begin
  if exists (select 1 from public.tasks where id = current_setting('test.attivita_a')::uuid) then
    raise exception 'FAIL 5: C vede l''attività di A';
  end if;
  update public.tasks set titolo = 'X' where id = current_setting('test.attivita_a')::uuid;
  get diagnostics n = row_count;
  if n <> 0 then
    raise exception 'FAIL 5: C ha modificato l''attività di A';
  end if;
  delete from public.tasks where id = current_setting('test.attivita_a')::uuid;
  get diagnostics n = row_count;
  if n <> 0 then
    raise exception 'FAIL 5: C ha cancellato l''attività di A';
  end if;
end $$;

-- Caso 6: C inserisce un'attività nella casa di A → bloccato dalla RLS.
do $$
begin
  insert into public.tasks (home_id, titolo)
  values (current_setting('test.casa_a')::uuid, 'Intrusa');
  raise exception 'FAIL 6: C ha inserito nella casa di A';
exception when insufficient_privilege then
  null;
end $$;

-- Caso 8b: C collega una spesa della sua casa all'attività di A → la FK
-- composta lo impedisce.
do $$
begin
  insert into public.expenses (home_id, titolo, importo, categoria, scadenza, attivita_id)
  values (current_setting('test.casa_c')::uuid, 'Furbo', 10, 'altro',
          date '2026-12-05', current_setting('test.attivita_a')::uuid);
  raise exception 'FAIL 8: C ha collegato una spesa all''attività di A';
exception when foreign_key_violation then
  null;
end $$;

-- ===== Utente A =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';

-- Caso 9: A elimina l'attività → la spesa resta, senza collegamento.
do $$
declare
  s public.expenses;
begin
  delete from public.tasks where id = current_setting('test.attivita_a')::uuid;
  select * into s from public.expenses where id = current_setting('test.spesa_a')::uuid;
  if s.id is null then
    raise exception 'FAIL 9: la spesa è sparita con l''attività';
  end if;
  if s.attivita_id is not null then
    raise exception 'FAIL 9: attivita_id = % dopo l''eliminazione', s.attivita_id;
  end if;
end $$;

-- A carica un PDF su un'attività personale e poi la consegna a B restando
-- riservata: la vedono solo A (chi l'ha creata) e B (l'assegnatario).
do $$
declare
  a uuid := auth.uid();
  b uuid := '00000000-0000-0000-0000-00000000000b';
  c uuid := '00000000-0000-0000-0000-00000000000c';
  allegato uuid := 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
  percorso text := current_setting('test.casa_a') || '/' || allegato || '.pdf';
  esito jsonb;
  id_attivita uuid;
begin
  begin
    perform public.salva_attivita(
      null, 'Non consegnabile', null, null, c, true, null, null, null
    );
    raise exception 'FAIL: assegnazione a un membro di un’altra casa riuscita';
  exception when raise_exception then
    if sqlerrm <> 'ASSEGNATARIO_NON_DISPONIBILE' then raise; end if;
  end;

  esito := public.salva_attivita(
    null, 'Appuntamento', null, date '2026-12-02', a, true, 'alta',
    540::smallint, 660::smallint
  );
  id_attivita := (esito->>'id')::uuid;
  insert into public.attachments (id, attivita_id, path, nome_file, tipo_mime, dimensione)
  values (allegato, id_attivita, percorso, 'orario.pdf', 'application/pdf', 1000);
  insert into storage.objects (bucket_id, name) values ('allegati', percorso);

  esito := public.salva_attivita(
    id_attivita, 'Appuntamento', null, date '2026-12-02', b, true, 'alta',
    540::smallint, 660::smallint
  );
  if esito->>'titolo' is distinct from 'Appuntamento'
    or (esito->>'assegnata_a')::uuid is distinct from b
    or not exists (select 1 from public.tasks where id = id_attivita)
    or not exists (select 1 from public.attachments where id = allegato)
    or not exists (select 1 from storage.objects where bucket_id = 'allegati' and name = percorso)
  then
    raise exception 'FAIL: A (chi l''ha creata) non vede più l''attività riservata';
  end if;
  perform set_config('test.attivita_privata', id_attivita::text, true);
  perform set_config('test.file_privato', percorso, true);
end $$;

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';
do $$
declare
  id_attivita uuid := current_setting('test.attivita_privata')::uuid;
begin
  if not exists (
    select 1 from public.tasks
    where id = id_attivita and assegnata_a = auth.uid()
      and solo_assegnatario and priorita = 'alta'
      and inizio_minuti = 540 and fine_minuti = 660
  ) or not exists (
    select 1 from storage.objects
    where bucket_id = 'allegati' and name = current_setting('test.file_privato')
  ) then
    raise exception 'FAIL: al destinatario mancano i dati o il file dell’attività';
  end if;

  begin
    insert into public.expenses (home_id, titolo, importo, categoria, scadenza, attivita_id)
    values (current_setting('test.casa_a')::uuid, 'Spesa', 10, 'altro',
            date '2026-12-02', id_attivita);
    raise exception 'FAIL: spesa collegata a un’attività privata';
  exception when foreign_key_violation then
    null;
  end;

  begin
    perform public.salva_attivita(
      id_attivita, 'Appuntamento', null, date '2026-12-02', auth.uid(), true,
      null, 660::smallint, 540::smallint
    );
    raise exception 'FAIL: la fine precede l’inizio';
  exception when check_violation then
    null;
  end;
end $$;

-- D (stessa casa, né creatore né assegnatario) non vede l'attività riservata.
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000d","role":"authenticated"}';
do $$
declare
  id_attivita uuid := current_setting('test.attivita_privata')::uuid;
begin
  if exists (select 1 from public.tasks where id = id_attivita)
    or exists (select 1 from public.attachments where attivita_id = id_attivita)
    or exists (
      select 1 from storage.objects
      where bucket_id = 'allegati' and name = current_setting('test.file_privato')
    )
  then
    raise exception 'FAIL: D vede un''attività riservata ad A e B';
  end if;
  update public.tasks set titolo = 'Rubata' where id = id_attivita;
  delete from public.tasks where id = id_attivita;
  begin
    perform public.salva_attivita(
      id_attivita, 'Rubata', null, null, auth.uid(), false, null, null, null
    );
    raise exception 'FAIL: D modifica un''attività riservata ad A e B';
  exception when raise_exception then
    if sqlerrm <> 'ATTIVITA_NON_ACCESSIBILE' then raise; end if;
  end;
end $$;

-- A (chi l'ha creata) la apre a tutta la casa: ora D la vede.
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';
do $$
declare
  id_attivita uuid := current_setting('test.attivita_privata')::uuid;
  esito jsonb;
begin
  esito := public.salva_attivita(
    id_attivita, 'Appuntamento', null, date '2026-12-02',
    '00000000-0000-0000-0000-00000000000b', false, 'alta',
    540::smallint, 660::smallint
  );
  if esito->>'titolo' is distinct from 'Appuntamento' then
    raise exception 'FAIL: A non riesce a modificare la sua attività riservata';
  end if;

  -- Un'attività assegnata a sé stessi e riservata: solo A.
  esito := public.salva_attivita(
    null, 'Solo mia', null, null, auth.uid(), true, null, null, null
  );
  perform set_config('test.attivita_solo_a', esito->>'id', true);
end $$;

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000d","role":"authenticated"}';
do $$
begin
  if not exists (
    select 1 from public.tasks
    where id = current_setting('test.attivita_privata')::uuid
      and titolo = 'Appuntamento' and not solo_assegnatario
  ) then
    raise exception 'FAIL: D non vede l''attività aperta a tutta la casa';
  end if;
  if exists (
    select 1 from public.tasks where id = current_setting('test.attivita_solo_a')::uuid
  ) then
    raise exception 'FAIL: D vede un''attività riservata solo ad A';
  end if;
end $$;

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';
do $$
begin
  if exists (
    select 1 from public.tasks where id = current_setting('test.attivita_solo_a')::uuid
  ) then
    raise exception 'FAIL: B vede un''attività riservata solo ad A';
  end if;
end $$;

-- Caso 10: anon non legge le attività.
set local role anon;
do $$
begin
  perform 1 from public.tasks;
  raise exception 'FAIL 10: anon legge tasks';
exception when insufficient_privilege then
  null;
end $$;

reset role;

select 'OK' as risultato;

rollback;
