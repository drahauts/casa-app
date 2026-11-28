-- Fase 4 – Metadati degli allegati e bucket privato.

create table public.attachments (
  id uuid primary key default gen_random_uuid(),
  home_id uuid not null default private.my_home_id()
    references public.homes (id) on delete cascade,
  spesa_id uuid,
  attivita_id uuid,
  path text not null unique,
  nome_file text not null check (char_length(nome_file) between 1 and 120),
  tipo_mime text not null
    check (tipo_mime in ('image/jpeg', 'image/png', 'image/webp', 'application/pdf')),
  dimensione integer not null check (dimensione between 1 and 10485760),
  caricato_da uuid default auth.uid() references auth.users (id) on delete set null,
  caricato_il timestamptz not null default now(),
  constraint attachments_one_owner check (num_nonnulls(spesa_id, attivita_id) = 1),
  constraint attachments_path_shape check (
    path ~ ('^' || home_id::text || '/' || id::text || '\.(jpg|png|webp|pdf)$')
  ),
  constraint attachments_spesa_home_fk
    foreign key (spesa_id, home_id)
    references public.expenses (id, home_id) on delete cascade,
  constraint attachments_attivita_home_fk
    foreign key (attivita_id, home_id)
    references public.tasks (id, home_id) on delete cascade
);

-- Le chiavi esterne composte vogliono un indice sulle stesse due colonne.
create index attachments_spesa_id_home_id_idx on public.attachments (spesa_id, home_id);
create index attachments_attivita_id_home_id_idx on public.attachments (attivita_id, home_id);

-- Lo stesso per expenses.attivita_id (la migrazione delle attività aveva
-- l'indice su una colonna sola: l'advisor lo segnala come non coprente).
drop index public.expenses_attivita_id_idx;
create index expenses_attivita_id_home_id_idx on public.expenses (attivita_id, home_id);
create index attachments_home_id_idx on public.attachments (home_id);
create index attachments_caricato_da_idx on public.attachments (caricato_da);

alter table public.attachments enable row level security;
create policy "allegati: leggo quelli della mia casa"
  on public.attachments for select to authenticated
  using (home_id = (select private.my_home_id()));
create policy "allegati: aggiungo nella mia casa"
  on public.attachments for insert to authenticated
  with check (home_id = (select private.my_home_id()));
create policy "allegati: cancello quelli della mia casa"
  on public.attachments for delete to authenticated
  using (home_id = (select private.my_home_id()));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('allegati', 'allegati', false, 10485760,
        array['image/jpeg', 'image/png', 'image/webp', 'application/pdf']);

create policy "allegati: carico solo nella cartella della mia casa"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'allegati'
    and name ~ ('^' || (select private.my_home_id())::text || '/[0-9a-f-]{36}\.(jpg|png|webp|pdf)$')
  );
create policy "allegati: leggo quelli della mia casa"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'allegati'
    and (storage.foldername(name))[1] = (select private.my_home_id())::text
  );
create policy "allegati: cancello quelli della mia casa"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'allegati'
    and (storage.foldername(name))[1] = (select private.my_home_id())::text
  );

revoke all on public.attachments from public, anon, authenticated;
grant select, delete on public.attachments to authenticated;
grant insert (id, home_id, spesa_id, attivita_id, path, nome_file, tipo_mime, dimensione)
  on public.attachments to authenticated;
