-- Test delle spese: tabella expenses, RLS, permessi per colonna e RPC
-- segna_pagata / annulla_pagata.
--
-- Gira dentro una transazione annullata (begin ... rollback): non lascia
-- dati nel database. Ogni verifica è un blocco `do $$ ... $$` che fa
-- `raise exception 'FAIL ...'` se qualcosa non va; se arriva in fondo,
-- il test stampa 'OK'.
--
-- Utenti finti:
--   A = proprietario di "Casa Rossi"
--   B = membro della casa di A
--   C = proprietario di "Casa Bianchi" (un estraneo per A e B)

begin;

insert into auth.users (id, instance_id, aud, role, email) values
  ('00000000-0000-0000-0000-00000000000a', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-a@example.com'),
  ('00000000-0000-0000-0000-00000000000b', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-b@example.com'),
  ('00000000-0000-0000-0000-00000000000c', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-c@example.com');

set local role authenticated;

-- ===== Preparazione: A crea la casa, B ci entra, C crea la sua =====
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

-- Caso 1: A inserisce "Affitto" → creata_da = A, non pagata.
do $$
declare
  s public.expenses;
begin
  insert into public.expenses (home_id, titolo, importo, categoria, scadenza)
  values (current_setting('test.casa_a')::uuid, 'Affitto', 850, 'affitto', date '2026-12-01')
  returning * into s;
  if s.creata_da is distinct from auth.uid() then
    raise exception 'FAIL 1: creata_da = %', s.creata_da;
  end if;
  if s.pagata_il is not null or s.pagata_da is not null then
    raise exception 'FAIL 1: la spesa nuova risulta pagata';
  end if;
  if s.importo_variabile or s.importo_stimato then
    raise exception 'FAIL 1: variabile/stimato dovevano essere false';
  end if;
  perform set_config('test.spesa_a', s.id::text, true);
end $$;

-- Caso 5: A non può spostare la spesa in un'altra casa (permesso di colonna).
do $$
begin
  update public.expenses set home_id = current_setting('test.casa_c')::uuid
  where id = current_setting('test.spesa_a')::uuid;
  raise exception 'FAIL 5: home_id modificato';
exception when insufficient_privilege then
  null;
end $$;

-- Caso 6: A non può scrivere a mano chi ha pagato (permesso di colonna).
do $$
begin
  update public.expenses set pagata_da = '00000000-0000-0000-0000-00000000000b'
  where id = current_setting('test.spesa_a')::uuid;
  raise exception 'FAIL 6: pagata_da modificato';
exception when insufficient_privilege then
  null;
end $$;

-- Caso 6b: nemmeno all'inserimento.
do $$
begin
  insert into public.expenses (home_id, titolo, importo, categoria, scadenza, pagata_il)
  values (current_setting('test.casa_a')::uuid, 'Furba', 1, 'altro', date '2026-12-01', now());
  raise exception 'FAIL 6b: pagata_il inserito';
exception when insufficient_privilege then
  null;
end $$;

-- Caso 10: i check rifiutano i valori sbagliati.
do $$
declare
  casa uuid := current_setting('test.casa_a')::uuid;
  prove text[][] := array[
    ['importo 0',   'x',    '0',  'altro', null],
    ['titolo spazi','  x ', '1',  'altro', null],
    ['titolo vuoto','',     '1',  'altro', null],
    ['categoria',   'x',    '1',  'cibo',  null],
    ['3 decimali',  'x',    '1.234', 'altro', null],
    ['troppo grande','x',   '100000000', 'altro', null],
    ['note lunghe', 'x',    '1',  'altro', repeat('n', 501)]
  ];
  i int;
begin
  for i in 1 .. array_length(prove, 1) loop
    begin
      insert into public.expenses (home_id, titolo, importo, categoria, scadenza, note)
      values (casa, prove[i][2], prove[i][3]::numeric, prove[i][4], date '2026-12-01', prove[i][5]);
      raise exception 'FAIL 10: accettato %', prove[i][1];
    exception when check_violation then
      null;
    end;
  end loop;
end $$;

-- ===== Utente C (estraneo) =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000c","role":"authenticated"}';

-- Caso 2b: C non vede la spesa di A.
do $$
begin
  if exists (select 1 from public.expenses) then
    raise exception 'FAIL 2: C vede spese di altre case';
  end if;
end $$;

-- Caso 3: C non modifica né cancella la spesa di A.
do $$
declare
  n int;
begin
  update public.expenses set titolo = 'Rubata' where id = current_setting('test.spesa_a')::uuid;
  get diagnostics n = row_count;
  if n <> 0 then
    raise exception 'FAIL 3: C ha modificato % righe', n;
  end if;
  delete from public.expenses where id = current_setting('test.spesa_a')::uuid;
  get diagnostics n = row_count;
  if n <> 0 then
    raise exception 'FAIL 3: C ha cancellato % righe', n;
  end if;
end $$;

-- Caso 4: C non inserisce spese nella casa di A.
do $$
begin
  insert into public.expenses (home_id, titolo, importo, categoria, scadenza)
  values (current_setting('test.casa_a')::uuid, 'Intrusa', 10, 'altro', date '2026-12-01');
  raise exception 'FAIL 4: C ha inserito nella casa di A';
exception when insufficient_privilege then
  null;
end $$;

-- Caso 8: C non paga né annulla la spesa di A; un id inesistente dà lo stesso errore.
do $$
declare
  ids uuid[] := array[current_setting('test.spesa_a')::uuid, gen_random_uuid()];
  i int;
begin
  for i in 1 .. 2 loop
    begin
      perform public.segna_pagata(ids[i]);
      raise exception 'FAIL 8: segna_pagata riuscita (%)', i;
    exception when raise_exception then
      if sqlerrm <> 'SPESA_NON_TROVATA' then
        raise exception 'FAIL 8: errore inatteso = %', sqlerrm;
      end if;
    end;
    begin
      perform public.annulla_pagata(ids[i]);
      raise exception 'FAIL 8: annulla_pagata riuscita (%)', i;
    exception when raise_exception then
      if sqlerrm <> 'SPESA_NON_TROVATA' then
        raise exception 'FAIL 8: errore inatteso = %', sqlerrm;
      end if;
    end;
  end loop;
end $$;

-- ===== Utente B (stessa casa di A) =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';

-- Caso 2: B vede la spesa di A.
do $$
begin
  if not exists (select 1 from public.expenses where id = current_setting('test.spesa_a')::uuid) then
    raise exception 'FAIL 2: B non vede la spesa di A';
  end if;
end $$;

-- Caso 7: B la segna come pagata; la seconda volta non cambia niente.
do $$
declare
  s1 public.expenses;
  s2 public.expenses;
begin
  select * into s1 from public.segna_pagata(current_setting('test.spesa_a')::uuid);
  if s1.pagata_da is distinct from auth.uid() or s1.pagata_il is null then
    raise exception 'FAIL 7: pagata_da = %, pagata_il = %', s1.pagata_da, s1.pagata_il;
  end if;
  select * into s2 from public.segna_pagata(current_setting('test.spesa_a')::uuid);
  if s2.pagata_il is distinct from s1.pagata_il or s2.pagata_da is distinct from s1.pagata_da then
    raise exception 'FAIL 7: la seconda chiamata ha cambiato il pagamento';
  end if;
end $$;

-- ===== Utente A =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';

-- Caso 9: A annulla il pagamento.
do $$
declare
  s public.expenses;
begin
  select * into s from public.annulla_pagata(current_setting('test.spesa_a')::uuid);
  if s.pagata_il is not null or s.pagata_da is not null then
    raise exception 'FAIL 9: il pagamento non è stato annullato';
  end if;
end $$;

-- Caso 9b: A modifica titolo e importo (colonne permesse).
do $$
declare
  n int;
begin
  update public.expenses set titolo = 'Affitto dicembre', importo = 870, importo_stimato = false
  where id = current_setting('test.spesa_a')::uuid;
  get diagnostics n = row_count;
  if n <> 1 then
    raise exception 'FAIL 9b: righe modificate = %', n;
  end if;
end $$;

-- Caso 12: A cancella la spesa → B non la vede più.
do $$
declare
  n int;
begin
  delete from public.expenses where id = current_setting('test.spesa_a')::uuid;
  get diagnostics n = row_count;
  if n <> 1 then
    raise exception 'FAIL 12: righe cancellate = %', n;
  end if;
end $$;

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';
do $$
begin
  if exists (select 1 from public.expenses) then
    raise exception 'FAIL 12: B vede ancora la spesa cancellata';
  end if;
end $$;

-- ===== Utente anonimo =====
set local role anon;
set local request.jwt.claims = '{"role":"anon"}';

-- Caso 11: anon non legge le spese e non chiama le RPC.
do $$
begin
  perform 1 from public.expenses;
  raise exception 'FAIL 11: anon legge expenses';
exception when insufficient_privilege then
  null;
end $$;

do $$
begin
  perform public.segna_pagata(gen_random_uuid());
  raise exception 'FAIL 11: anon chiama segna_pagata';
exception when insufficient_privilege then
  null;
end $$;

select 'OK' as risultato;

rollback;
