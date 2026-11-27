-- Fase 2 – Onboarding: profili, case e membri.
--
-- Regole di sicurezza:
-- * RLS attiva su ogni tabella, permessi (GRANT) espliciti solo ad authenticated;
-- * homes e home_members non si scrivono mai direttamente: solo tramite le
--   RPC public.create_home e public.join_home;
-- * le funzioni security definer stanno nello schema private, che la Data API
--   non espone, e hanno search_path vuoto.

-- ============================================================
-- 1. Schema private
-- ============================================================

create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

-- ============================================================
-- 2. Tabelle
-- ============================================================

create table public.profiles (
  id        uuid primary key references auth.users (id) on delete cascade,
  nome      text not null
            check (char_length(nome) between 1 and 50 and nome = btrim(nome)),
  foto_path text,
  creato_il timestamptz not null default now()
);

create table public.homes (
  id            uuid primary key default gen_random_uuid(),
  nome          text not null
                check (char_length(nome) between 1 and 50 and nome = btrim(nome)),
  codice_invito text not null unique
                check (codice_invito ~ '^[A-HJ-NP-Z2-9]{8}$'),
  creata_da     uuid not null references auth.users (id),
  creata_il     timestamptz not null default now()
);

-- Indice sulla chiave esterna (Postgres non lo crea da solo).
create index homes_creata_da_idx on public.homes (creata_da);

create table public.home_members (
  home_id    uuid not null references public.homes (id) on delete cascade,
  -- unique: una sola casa per utente.
  user_id    uuid not null unique references auth.users (id) on delete cascade,
  ruolo      text not null check (ruolo in ('proprietario', 'membro')),
  entrato_il timestamptz not null default now(),
  primary key (home_id, user_id)
);

alter table public.profiles     enable row level security;
alter table public.homes        enable row level security;
alter table public.home_members enable row level security;

-- ============================================================
-- 3. Funzioni di supporto (schema private)
-- ============================================================

-- La casa dell'utente corrente (null se non ne ha una).
-- security definer: legge home_members senza passare dalla RLS, così le
-- policy che la usano non finiscono in un giro infinito.
create function private.my_home_id()
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select home_id
  from public.home_members
  where user_id = (select auth.uid());
$$;

-- Codice d'invito casuale: 8 caratteri dall'alfabeto senza 0/O/1/I.
-- 32 simboli: ogni byte casuale (0–255) diviso per 32 dà un resto uniforme.
create function private.new_invite_code()
returns text
language plpgsql
volatile
set search_path = ''
as $$
declare
  alfabeto constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  byte_casuali bytea := extensions.gen_random_bytes(8);
  codice text := '';
begin
  for i in 0..7 loop
    codice := codice || substr(alfabeto, get_byte(byte_casuali, i) % 32 + 1, 1);
  end loop;
  return codice;
end;
$$;

-- Gli errori usano raise exception senza errcode: Postgres usa P0001.
create function private.create_home_impl(p_nome text)
returns public.homes
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_nome text := btrim(coalesce(p_nome, ''));
  v_casa public.homes;
  v_tentativi int := 0;
begin
  if v_uid is null then
    raise exception 'NON_AUTENTICATO';
  end if;
  if char_length(v_nome) not between 1 and 50 then
    raise exception 'NOME_CASA_NON_VALIDO';
  end if;
  if exists (select 1 from public.home_members where user_id = v_uid) then
    raise exception 'HAI_GIA_UNA_CASA';
  end if;

  -- Se il codice esiste già (molto raro) se ne genera un altro.
  loop
    v_tentativi := v_tentativi + 1;
    begin
      insert into public.homes (nome, codice_invito, creata_da)
      values (v_nome, private.new_invite_code(), v_uid)
      returning * into v_casa;
      exit;
    exception when unique_violation then
      if v_tentativi >= 10 then
        raise;
      end if;
    end;
  end loop;

  begin
    insert into public.home_members (home_id, user_id, ruolo)
    values (v_casa.id, v_uid, 'proprietario');
  exception when unique_violation then
    -- Due richieste quasi contemporanee dello stesso utente.
    raise exception 'HAI_GIA_UNA_CASA';
  end;

  return v_casa;
end;
$$;

create function private.join_home_impl(p_codice text)
returns public.homes
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_codice text := upper(btrim(coalesce(p_codice, '')));
  v_casa public.homes;
begin
  if v_uid is null then
    raise exception 'NON_AUTENTICATO';
  end if;
  -- Prima di cercare il codice: chi ha già una casa riceve sempre lo stesso
  -- errore, così non può scoprire se un codice esiste.
  if exists (select 1 from public.home_members where user_id = v_uid) then
    raise exception 'HAI_GIA_UNA_CASA';
  end if;

  select * into v_casa
  from public.homes
  where codice_invito = v_codice;

  if not found then
    raise exception 'CODICE_NON_VALIDO';
  end if;

  begin
    insert into public.home_members (home_id, user_id, ruolo)
    values (v_casa.id, v_uid, 'membro');
  exception when unique_violation then
    raise exception 'HAI_GIA_UNA_CASA';
  end;

  return v_casa;
end;
$$;

-- ============================================================
-- 4. RPC pubbliche (security invoker)
-- ============================================================

create function public.create_home(p_nome text)
returns public.homes
language sql
security invoker
set search_path = ''
as $$
  select * from private.create_home_impl(p_nome);
$$;

create function public.join_home(p_codice text)
returns public.homes
language sql
security invoker
set search_path = ''
as $$
  select * from private.join_home_impl(p_codice);
$$;

-- ============================================================
-- 5. Policy RLS
-- ============================================================

create policy "profili: leggo il mio e quelli della mia casa"
on public.profiles for select
to authenticated
using (
  id = (select auth.uid())
  or id in (
    select user_id
    from public.home_members
    where home_id = (select private.my_home_id())
  )
);

create policy "profili: creo solo il mio"
on public.profiles for insert
to authenticated
with check (id = (select auth.uid()));

create policy "profili: modifico solo il mio"
on public.profiles for update
to authenticated
using (id = (select auth.uid()))
with check (id = (select auth.uid()));

create policy "case: vedo solo la mia"
on public.homes for select
to authenticated
using (id = (select private.my_home_id()));

create policy "membri: vedo quelli della mia casa"
on public.home_members for select
to authenticated
using (home_id = (select private.my_home_id()));

-- ============================================================
-- 6. Permessi (GRANT)
-- ============================================================

-- Tabelle: si parte da zero e si dà solo il necessario.
revoke all on public.profiles, public.homes, public.home_members
  from public, anon, authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select on public.homes, public.home_members to authenticated;

-- Funzioni: Postgres dà execute a tutti (public) per default; lo togliamo.
revoke all on function private.my_home_id()           from public, anon, authenticated;
revoke all on function private.new_invite_code()      from public, anon, authenticated;
revoke all on function private.create_home_impl(text) from public, anon, authenticated;
revoke all on function private.join_home_impl(text)   from public, anon, authenticated;
revoke all on function public.create_home(text)       from public, anon, authenticated;
revoke all on function public.join_home(text)         from public, anon, authenticated;

-- my_home_id serve alle policy; le *_impl alle RPC (che sono security invoker).
-- new_invite_code la chiama solo create_home_impl, che gira come proprietario.
grant execute on function private.my_home_id()           to authenticated;
grant execute on function private.create_home_impl(text) to authenticated;
grant execute on function private.join_home_impl(text)   to authenticated;
grant execute on function public.create_home(text)       to authenticated;
grant execute on function public.join_home(text)         to authenticated;
