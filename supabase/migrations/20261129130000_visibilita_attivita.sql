-- Un'attività riservata (solo_assegnatario) è visibile a chi l'ha creata e
-- a chi è assegnata; prima la vedeva solo l'assegnatario.
-- creata_da non è scrivibile dai client (permessi per colonna), quindi non
-- si può usare per guadagnare l'accesso a un'attività altrui.

alter policy "attivita: leggo quelle della mia casa" on public.tasks
  using (
    home_id = (select private.my_home_id())
    and (
      not solo_assegnatario
      or assegnata_a = (select auth.uid())
      or creata_da = (select auth.uid())
    )
  );
alter policy "attivita: modifico quelle della mia casa" on public.tasks
  using (
    home_id = (select private.my_home_id())
    and (
      not solo_assegnatario
      or assegnata_a = (select auth.uid())
      or creata_da = (select auth.uid())
    )
  )
  with check (
    home_id = (select private.my_home_id())
    and (
      not solo_assegnatario
      or assegnata_a = (select auth.uid())
      or creata_da = (select auth.uid())
    )
  );
alter policy "attivita: cancello quelle della mia casa" on public.tasks
  using (
    home_id = (select private.my_home_id())
    and (
      not solo_assegnatario
      or assegnata_a = (select auth.uid())
      or creata_da = (select auth.uid())
    )
  );

-- Stesse regole nel salvataggio. Restituisce solo l'id quando chi salva non
-- può più vedere l'attività (un assegnatario che la passa a un altro membro
-- mentre resta riservata).
create or replace function private.salva_attivita_impl(
  p_id uuid, p_titolo text, p_descrizione text, p_scadenza date,
  p_assegnata_a uuid, p_solo_assegnatario boolean, p_priorita text,
  p_inizio_minuti smallint, p_fine_minuti smallint
)
returns jsonb
language plpgsql security definer
set search_path = ''
as $$
declare
  v_utente uuid := auth.uid();
  v_casa uuid := private.my_home_id();
  v_attivita public.tasks;
begin
  if v_utente is null or v_casa is null then
    raise exception 'ATTIVITA_NON_ACCESSIBILE';
  end if;
  if (p_solo_assegnatario and p_assegnata_a is null)
    or (p_assegnata_a is not null and not exists (
      select 1 from public.home_members
      where home_id = v_casa and user_id = p_assegnata_a
    )) then
    raise exception 'ASSEGNATARIO_NON_DISPONIBILE';
  end if;

  if p_id is null then
    insert into public.tasks (
      home_id, creata_da, titolo, descrizione, scadenza,
      assegnata_a, solo_assegnatario, priorita, inizio_minuti, fine_minuti
    ) values (
      v_casa, v_utente, p_titolo, p_descrizione, p_scadenza,
      p_assegnata_a, p_solo_assegnatario, p_priorita, p_inizio_minuti, p_fine_minuti
    )
    returning * into v_attivita;
  else
    perform 1 from public.tasks
    where id = p_id and home_id = v_casa
      and (not solo_assegnatario or assegnata_a = v_utente or creata_da = v_utente)
    for update;
    if not found then
      raise exception 'ATTIVITA_NON_ACCESSIBILE';
    end if;
    if p_solo_assegnatario and exists (
      select 1 from public.expenses where attivita_id = p_id and home_id = v_casa
    ) then
      raise exception 'ATTIVITA_CON_SPESE';
    end if;

    update public.tasks set
      titolo = p_titolo,
      descrizione = p_descrizione,
      scadenza = p_scadenza,
      assegnata_a = p_assegnata_a,
      solo_assegnatario = p_solo_assegnatario,
      priorita = p_priorita,
      inizio_minuti = p_inizio_minuti,
      fine_minuti = p_fine_minuti
    where id = p_id
    returning * into v_attivita;
  end if;

  if v_attivita.solo_assegnatario
    and v_attivita.assegnata_a is distinct from v_utente
    and v_attivita.creata_da is distinct from v_utente then
    return jsonb_build_object('id', v_attivita.id);
  end if;
  return to_jsonb(v_attivita);
end;
$$;
