-- Fase 4 – Attività e collegamento opzionale delle spese.

-- La FK composta impedisce di collegare una spesa all'attività di un'altra casa.
alter table public.expenses
  add constraint expenses_id_home_id_key unique (id, home_id);

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  home_id uuid not null default private.my_home_id()
    references public.homes (id) on delete cascade,
  titolo text not null
    check (char_length(titolo) between 1 and 100 and titolo = btrim(titolo)),
  descrizione text check (descrizione is null or char_length(descrizione) <= 1000),
  scadenza date,
  fatta_il timestamptz,
  fatta_da uuid references auth.users (id) on delete set null,
  creata_da uuid default auth.uid() references auth.users (id) on delete set null,
  creata_il timestamptz not null default now(),
  constraint tasks_id_home_id_key unique (id, home_id)
);

create index tasks_home_id_fatta_il_idx on public.tasks (home_id, fatta_il);
create index tasks_fatta_da_idx on public.tasks (fatta_da);
create index tasks_creata_da_idx on public.tasks (creata_da);

alter table public.tasks enable row level security;

create policy "attivita: leggo quelle della mia casa"
  on public.tasks for select to authenticated
  using (home_id = (select private.my_home_id()));
create policy "attivita: aggiungo nella mia casa"
  on public.tasks for insert to authenticated
  with check (home_id = (select private.my_home_id()));
create policy "attivita: modifico quelle della mia casa"
  on public.tasks for update to authenticated
  using (home_id = (select private.my_home_id()))
  with check (home_id = (select private.my_home_id()));
create policy "attivita: cancello quelle della mia casa"
  on public.tasks for delete to authenticated
  using (home_id = (select private.my_home_id()));

create function private.tasks_imposta_fatta_da()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.fatta_il is null then
    new.fatta_da := null;
  elsif tg_op = 'INSERT' or old.fatta_il is null then
    new.fatta_da := (select auth.uid());
  end if;
  return new;
end;
$$;

revoke all on function private.tasks_imposta_fatta_da() from public, anon, authenticated;
create trigger tasks_imposta_fatta_da
  before insert or update of fatta_il on public.tasks
  for each row execute function private.tasks_imposta_fatta_da();

alter table public.expenses add column attivita_id uuid;
alter table public.expenses
  add constraint expenses_attivita_home_fk
  foreign key (attivita_id, home_id)
  references public.tasks (id, home_id)
  on delete set null (attivita_id);
create index expenses_attivita_id_idx on public.expenses (attivita_id);

grant insert (attivita_id) on public.expenses to authenticated;
grant update (attivita_id) on public.expenses to authenticated;

revoke all on public.tasks from public, anon, authenticated;
grant select, delete on public.tasks to authenticated;
grant insert (home_id, titolo, descrizione, scadenza) on public.tasks to authenticated;
grant update (titolo, descrizione, scadenza, fatta_il) on public.tasks to authenticated;

