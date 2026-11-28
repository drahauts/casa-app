-- Fase 3 – Spese.
--
-- Regole di sicurezza (come la Fase 2):
-- * RLS attiva: ognuno vede e modifica solo le spese della propria casa;
-- * permessi (GRANT) espliciti solo ad authenticated, e per COLONNA:
--   home_id non si cambia dopo l'inserimento, e le colonne del pagamento
--   (pagata_il, pagata_da) si scrivono solo con le RPC segna_pagata e
--   annulla_pagata, così "chi ha pagato" è sempre l'utente vero;
-- * le funzioni security definer stanno nello schema private, con
--   search_path vuoto, e controllano la casa dell'utente.
--
-- Ricorrenza, generata_da e attività collegata arriveranno nelle Fasi 4 e 5.

-- ============================================================
-- 1. Tabella
-- ============================================================

create table public.expenses (
  id                uuid primary key default gen_random_uuid(),
  home_id           uuid not null references public.homes (id) on delete cascade,
  titolo            text not null
                    check (char_length(titolo) between 1 and 80 and titolo = btrim(titolo)),
  -- numeric senza scala fissa: con numeric(10,2) Postgres arrotonderebbe
  -- 12,345 a 12,35 senza dire niente; così invece lo rifiuta.
  importo           numeric not null
                    check (importo > 0 and importo <= 99999999.99 and importo = round(importo, 2)),
  categoria         text not null
                    check (categoria in ('affitto', 'condominio', 'luce', 'gas',
                                         'acqua', 'internet', 'manutenzione', 'altro')),
  scadenza          date not null,
  importo_variabile boolean not null default false,
  -- true = importo copiato da una spesa precedente, non ancora quello vero.
  importo_stimato   boolean not null default false,
  note              text check (char_length(note) <= 500),
  pagata_il         timestamptz,
  pagata_da         uuid references auth.users (id) on delete set null,
  creata_da         uuid default auth.uid() references auth.users (id) on delete set null,
  creata_il         timestamptz not null default now(),
  -- pagata_da può diventare null se l'utente cancella l'account: per
  -- questo il controllo è in una sola direzione.
  constraint expenses_pagata_da_solo_se_pagata
    check (pagata_da is null or pagata_il is not null)
);

-- Le liste chiedono sempre "le spese di una casa, per scadenza".
create index expenses_home_id_scadenza_idx on public.expenses (home_id, scadenza);
-- Indici sulle chiavi esterne (Postgres non li crea da solo).
create index expenses_pagata_da_idx on public.expenses (pagata_da);
create index expenses_creata_da_idx on public.expenses (creata_da);

alter table public.expenses enable row level security;

-- ============================================================
-- 2. Policy RLS
-- ============================================================

create policy "spese: vedo quelle della mia casa"
on public.expenses for select
to authenticated
using (home_id = (select private.my_home_id()));

create policy "spese: aggiungo nella mia casa"
on public.expenses for insert
to authenticated
with check (home_id = (select private.my_home_id()));

create policy "spese: modifico quelle della mia casa"
on public.expenses for update
to authenticated
using (home_id = (select private.my_home_id()))
with check (home_id = (select private.my_home_id()));

create policy "spese: cancello quelle della mia casa"
on public.expenses for delete
to authenticated
using (home_id = (select private.my_home_id()));

-- ============================================================
-- 3. Pagamento (schema private + RPC pubbliche)
-- ============================================================

-- Gli errori usano raise exception senza errcode: Postgres usa P0001.
-- "Non esiste" e "è di un'altra casa" danno lo stesso errore, così non si
-- scopre se una spesa esiste.
create function private.segna_pagata_impl(p_id uuid)
returns public.expenses
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_spesa public.expenses;
begin
  if v_uid is null then
    raise exception 'NON_AUTENTICATO';
  end if;

  -- Se è già pagata (per esempio dall'altra persona un attimo prima) si
  -- restituisce com'è: chi l'ha pagata per primo resta.
  update public.expenses
  set pagata_il = now(), pagata_da = v_uid
  where id = p_id
    and home_id = (select private.my_home_id())
    and pagata_il is null
  returning * into v_spesa;

  if not found then
    select * into v_spesa
    from public.expenses
    where id = p_id
      and home_id = (select private.my_home_id());
    if not found then
      raise exception 'SPESA_NON_TROVATA';
    end if;
  end if;

  return v_spesa;
end;
$$;

create function private.annulla_pagata_impl(p_id uuid)
returns public.expenses
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_spesa public.expenses;
begin
  if v_uid is null then
    raise exception 'NON_AUTENTICATO';
  end if;

  update public.expenses
  set pagata_il = null, pagata_da = null
  where id = p_id
    and home_id = (select private.my_home_id())
  returning * into v_spesa;

  if not found then
    raise exception 'SPESA_NON_TROVATA';
  end if;

  return v_spesa;
end;
$$;

create function public.segna_pagata(p_id uuid)
returns public.expenses
language sql
security invoker
set search_path = ''
as $$
  select * from private.segna_pagata_impl(p_id);
$$;

create function public.annulla_pagata(p_id uuid)
returns public.expenses
language sql
security invoker
set search_path = ''
as $$
  select * from private.annulla_pagata_impl(p_id);
$$;

-- ============================================================
-- 4. Permessi (GRANT)
-- ============================================================

revoke all on public.expenses from public, anon, authenticated;
grant select, delete on public.expenses to authenticated;
grant insert (home_id, titolo, importo, categoria, scadenza,
              importo_variabile, importo_stimato, note)
  on public.expenses to authenticated;
grant update (titolo, importo, categoria, scadenza,
              importo_variabile, importo_stimato, note)
  on public.expenses to authenticated;

-- Funzioni: Postgres dà execute a tutti (public) per default; lo togliamo.
revoke all on function private.segna_pagata_impl(uuid)   from public, anon, authenticated;
revoke all on function private.annulla_pagata_impl(uuid) from public, anon, authenticated;
revoke all on function public.segna_pagata(uuid)         from public, anon, authenticated;
revoke all on function public.annulla_pagata(uuid)       from public, anon, authenticated;

-- Le *_impl servono alle RPC, che sono security invoker.
grant execute on function private.segna_pagata_impl(uuid)   to authenticated;
grant execute on function private.annulla_pagata_impl(uuid) to authenticated;
grant execute on function public.segna_pagata(uuid)         to authenticated;
grant execute on function public.annulla_pagata(uuid)       to authenticated;
