alter table public.tasks
  add column assegnata_a uuid,
  add column solo_assegnatario boolean not null default false,
  add column priorita text check (priorita in ('bassa', 'media', 'alta')),
  add column inizio_minuti smallint check (inizio_minuti between 0 and 1439),
  add column fine_minuti smallint check (fine_minuti between 0 and 1439),
  add constraint tasks_assegnatario_membro_fk
    foreign key (home_id, assegnata_a)
    references public.home_members (home_id, user_id)
    on delete set null (assegnata_a),
  add constraint tasks_data_orario_check check (
    scadenza is not null or (inizio_minuti is null and fine_minuti is null)
  ),
  add constraint tasks_intervallo_check check (inizio_minuti < fine_minuti);

create index tasks_home_id_assegnata_a_idx on public.tasks (home_id, assegnata_a);

alter policy "attivita: leggo quelle della mia casa" on public.tasks
  using (
    home_id = (select private.my_home_id())
    and (not solo_assegnatario or assegnata_a = (select auth.uid()))
  );
alter policy "attivita: modifico quelle della mia casa" on public.tasks
  using (
    home_id = (select private.my_home_id())
    and (not solo_assegnatario or assegnata_a = (select auth.uid()))
  )
  with check (
    home_id = (select private.my_home_id())
    and (not solo_assegnatario or assegnata_a = (select auth.uid()))
  );
alter policy "attivita: cancello quelle della mia casa" on public.tasks
  using (
    home_id = (select private.my_home_id())
    and (not solo_assegnatario or assegnata_a = (select auth.uid()))
  );

-- Dopo una consegna privata il mittente può ricevere la ricevuta del
-- salvataggio (id), mentre il resto della riga diventa visibile al destinatario.
create function private.salva_attivita_impl(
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
      and (not solo_assegnatario or assegnata_a = v_utente)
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

  if v_attivita.solo_assegnatario and v_attivita.assegnata_a <> v_utente then
    return jsonb_build_object('id', v_attivita.id);
  end if;
  return to_jsonb(v_attivita);
end;
$$;

create function public.salva_attivita(
  p_id uuid, p_titolo text, p_descrizione text, p_scadenza date,
  p_assegnata_a uuid, p_solo_assegnatario boolean, p_priorita text,
  p_inizio_minuti smallint, p_fine_minuti smallint
)
returns jsonb
language sql security invoker
set search_path = ''
as $$
  select private.salva_attivita_impl(
    p_id, p_titolo, p_descrizione, p_scadenza, p_assegnata_a,
    p_solo_assegnatario, p_priorita, p_inizio_minuti, p_fine_minuti
  );
$$;

revoke all on function private.salva_attivita_impl(
  uuid, text, text, date, uuid, boolean, text, smallint, smallint
) from public, anon, authenticated;
revoke all on function public.salva_attivita(
  uuid, text, text, date, uuid, boolean, text, smallint, smallint
) from public, anon, authenticated;
grant execute on function private.salva_attivita_impl(
  uuid, text, text, date, uuid, boolean, text, smallint, smallint
) to authenticated;
grant execute on function public.salva_attivita(
  uuid, text, text, date, uuid, boolean, text, smallint, smallint
) to authenticated;

-- Una spesa è condivisa con la casa. Il lock impedisce che un'attività
-- diventi privata mentre un altro membro le sta collegando una spesa.
create function private.spesa_attivita_condivisa()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.attivita_id is null then
    return new;
  end if;
  if tg_op = 'UPDATE' and new.attivita_id is not distinct from old.attivita_id then
    return new;
  end if;
  perform 1 from public.tasks
  where id = new.attivita_id and home_id = new.home_id and not solo_assegnatario
  for share;
  if not found then
    raise exception 'La spesa richiede un''attività condivisa della stessa casa'
      using errcode = '23503';
  end if;
  return new;
end;
$$;
revoke all on function private.spesa_attivita_condivisa() from public, anon, authenticated;
create trigger expenses_attivita_condivisa
  before insert or update of attivita_id on public.expenses
  for each row execute function private.spesa_attivita_condivisa();

-- Il riferimento a tasks viene letto con le stesse regole di un'attività.
create policy "allegati: rispetto la visibilita dell'attivita"
  on public.attachments as restrictive for all to authenticated
  using (
    attivita_id is null or exists (select 1 from public.tasks where id = attivita_id)
  )
  with check (
    attivita_id is null or exists (select 1 from public.tasks where id = attivita_id)
  );

-- I file diventano accessibili soltanto dopo la creazione dei metadati.
create policy "allegati: rispetto la visibilita del record"
  on storage.objects as restrictive for all to authenticated
  using (
    bucket_id <> 'allegati'
    or exists (select 1 from public.attachments where path = name)
  )
  with check (
    bucket_id <> 'allegati'
    or exists (select 1 from public.attachments where path = name)
  );
