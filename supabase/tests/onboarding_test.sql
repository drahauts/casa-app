-- Test dell'onboarding: tabelle profiles/homes/home_members, RLS e RPC.
--
-- Gira dentro una transazione annullata (begin ... rollback): non lascia
-- dati nel database. Ogni verifica è un blocco `do $$ ... $$` che fa
-- `raise exception 'FAIL ...'` se qualcosa non va; se arriva in fondo,
-- il test stampa 'OK'.
--
-- Utenti finti:
--   A = proprietario di "Casa Rossi"
--   B = entra nella casa di A con il codice
--   C = proprietario di "Casa Bianchi" (un estraneo per A e B)

begin;

insert into auth.users (id, instance_id, aud, role, email) values
  ('00000000-0000-0000-0000-00000000000a', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-a@example.com'),
  ('00000000-0000-0000-0000-00000000000b', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-b@example.com'),
  ('00000000-0000-0000-0000-00000000000c', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'test-c@example.com');

-- ===== Utente A =====
set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}';

insert into public.profiles (id, nome) values ('00000000-0000-0000-0000-00000000000a', 'Anna');

-- Caso 1: A crea "Casa Rossi" → codice di 8 caratteri dell'alfabeto, ruolo proprietario.
do $$
declare
  h public.homes;
begin
  select * into h from public.create_home('Casa Rossi');
  if h.nome <> 'Casa Rossi' then
    raise exception 'FAIL 1: nome della casa = %', h.nome;
  end if;
  if h.codice_invito !~ '^[A-HJ-NP-Z2-9]{8}$' then
    raise exception 'FAIL 1: codice non valido = %', h.codice_invito;
  end if;
  if (select ruolo from public.home_members where user_id = auth.uid()) is distinct from 'proprietario' then
    raise exception 'FAIL 1: A non è proprietario';
  end if;
  -- Il codice e l'id della casa servono ai casi successivi.
  perform set_config('test.codice_a', h.codice_invito, true);
  perform set_config('test.casa_a', h.id::text, true);
end $$;

-- Caso 2: A chiama di nuovo create_home → HAI_GIA_UNA_CASA.
do $$
begin
  perform public.create_home('Seconda casa');
  raise exception 'FAIL 2: create_home doveva fallire';
exception when raise_exception then
  if sqlerrm <> 'HAI_GIA_UNA_CASA' then
    raise exception 'FAIL 2: errore inatteso = %', sqlerrm;
  end if;
end $$;

-- ===== Utente B =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';

insert into public.profiles (id, nome) values ('00000000-0000-0000-0000-00000000000b', 'Bruno');

-- Caso 3: B usa un codice sbagliato → CODICE_NON_VALIDO.
do $$
begin
  perform public.join_home('ZZZZ2222');
  raise exception 'FAIL 3: join_home doveva fallire';
exception when raise_exception then
  if sqlerrm <> 'CODICE_NON_VALIDO' then
    raise exception 'FAIL 3: errore inatteso = %', sqlerrm;
  end if;
end $$;

-- Caso 4: B usa il codice di A in minuscolo e con spazi → entra come membro.
do $$
declare
  h public.homes;
begin
  select * into h from public.join_home('  ' || lower(current_setting('test.codice_a')) || ' ');
  if h.id::text <> current_setting('test.casa_a') then
    raise exception 'FAIL 4: B è entrato nella casa sbagliata';
  end if;
  if (select ruolo from public.home_members where user_id = auth.uid()) is distinct from 'membro' then
    raise exception 'FAIL 4: B non è membro';
  end if;
end $$;

-- ===== Utente C =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000c","role":"authenticated"}';

insert into public.profiles (id, nome) values ('00000000-0000-0000-0000-00000000000c', 'Carla');

-- Caso 10: nome della casa vuoto o troppo lungo → NOME_CASA_NON_VALIDO.
do $$
begin
  perform public.create_home('   ');
  raise exception 'FAIL 10: create_home(spazi) doveva fallire';
exception when raise_exception then
  if sqlerrm <> 'NOME_CASA_NON_VALIDO' then
    raise exception 'FAIL 10: errore inatteso = %', sqlerrm;
  end if;
end $$;

do $$
begin
  perform public.create_home(repeat('x', 51));
  raise exception 'FAIL 10: create_home(51 caratteri) doveva fallire';
exception when raise_exception then
  if sqlerrm <> 'NOME_CASA_NON_VALIDO' then
    raise exception 'FAIL 10: errore inatteso = %', sqlerrm;
  end if;
end $$;

-- Caso 5: C crea "Casa Bianchi" (con spazi ai bordi) e non vede niente della casa di A.
do $$
declare
  h public.homes;
begin
  select * into h from public.create_home('  Casa Bianchi  ');
  if h.nome <> 'Casa Bianchi' then
    raise exception 'FAIL 5: il nome non è stato ripulito = "%"', h.nome;
  end if;
  if (select count(*) from public.homes) <> 1 then
    raise exception 'FAIL 5: C vede case che non sono sue';
  end if;
  if exists (select 1 from public.home_members where home_id::text = current_setting('test.casa_a')) then
    raise exception 'FAIL 5: C vede i membri della casa di A';
  end if;
  if exists (select 1 from public.profiles where id = '00000000-0000-0000-0000-00000000000a') then
    raise exception 'FAIL 5: C vede il profilo di A';
  end if;
end $$;

-- ===== Di nuovo l'utente B =====
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}';

-- Caso 6: B vede il profilo di A (stessa casa), ma non quello di C.
do $$
begin
  if not exists (select 1 from public.profiles where id = '00000000-0000-0000-0000-00000000000a') then
    raise exception 'FAIL 6: B non vede il profilo di A';
  end if;
  if exists (select 1 from public.profiles where id = '00000000-0000-0000-0000-00000000000c') then
    raise exception 'FAIL 6: B vede il profilo di C';
  end if;
  if (select count(*) from public.home_members) <> 2 then
    raise exception 'FAIL 6: B dovrebbe vedere 2 membri';
  end if;
end $$;

-- Caso 7: B prova a cambiare il nome di A → 0 righe modificate.
do $$
declare
  n int;
begin
  update public.profiles set nome = 'X' where id = '00000000-0000-0000-0000-00000000000a';
  get diagnostics n = row_count;
  if n <> 0 then
    raise exception 'FAIL 7: B ha modificato il profilo di A';
  end if;
end $$;

-- Caso 8: B prova a scrivere direttamente in home_members e homes → permesso negato.
do $$
begin
  insert into public.home_members (home_id, user_id, ruolo)
  values (current_setting('test.casa_a')::uuid, '00000000-0000-0000-0000-00000000000c', 'membro');
  raise exception 'FAIL 8: insert diretto in home_members riuscito';
exception when insufficient_privilege then
  null; -- è quello che ci aspettiamo
end $$;

do $$
begin
  update public.homes set nome = 'X';
  raise exception 'FAIL 8: update diretto di homes riuscito';
exception when insufficient_privilege then
  null;
end $$;

-- Caso 11: un utente senza id (auth.uid() nullo) → NON_AUTENTICATO.
set local request.jwt.claims = '{"role":"authenticated"}';

do $$
begin
  perform public.create_home('Casa fantasma');
  raise exception 'FAIL 11: create_home senza utente doveva fallire';
exception when raise_exception then
  if sqlerrm <> 'NON_AUTENTICATO' then
    raise exception 'FAIL 11: errore inatteso = %', sqlerrm;
  end if;
end $$;

-- ===== Utente anonimo (non autenticato) =====
reset role;
set local role anon;
set local request.jwt.claims = '{"role":"anon"}';

-- Caso 9: anon non può leggere homes né chiamare le RPC.
do $$
begin
  perform 1 from public.homes;
  raise exception 'FAIL 9: anon legge homes';
exception when insufficient_privilege then
  null;
end $$;

do $$
begin
  perform public.join_home('ABCD2345');
  raise exception 'FAIL 9: anon chiama join_home';
exception when insufficient_privilege then
  null;
end $$;

reset role;

-- Caso 12: si può cancellare l'account di chi ha creato la casa;
-- la casa resta agli altri membri (creata_da diventa null).
do $$
begin
  delete from auth.users where id = '00000000-0000-0000-0000-00000000000a';
  if not exists (select 1 from public.homes
                 where id::text = current_setting('test.casa_a') and creata_da is null) then
    raise exception 'FAIL 12: la casa di A non è rimasta con creata_da null';
  end if;
  if not exists (select 1 from public.home_members
                 where home_id::text = current_setting('test.casa_a')
                   and user_id = '00000000-0000-0000-0000-00000000000b') then
    raise exception 'FAIL 12: B non è più nella casa';
  end if;
end $$;

select 'OK' as risultato;

rollback;
