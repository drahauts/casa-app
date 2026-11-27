-- Correzioni dalla revisione finale della Fase 2.

-- 1. Chi ha creato una casa può cancellare il proprio account: la casa resta
--    agli altri membri e creata_da diventa null. Il proprietario attuale si
--    legge comunque da home_members.ruolo.
alter table public.homes alter column creata_da drop not null;
alter table public.homes drop constraint homes_creata_da_fkey;
alter table public.homes
  add constraint homes_creata_da_fkey
  foreign key (creata_da) references auth.users (id) on delete set null;

-- 2. Nel bucket avatars ognuno può avere solo <user_id>/avatar.<jpg|png|webp>:
--    niente file con altri nomi o sottocartelle (che riempirebbero lo spazio).
drop policy "avatars: carico solo nella mia cartella" on storage.objects;
drop policy "avatars: sostituisco solo la mia foto" on storage.objects;

create policy "avatars: carico solo la mia foto"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'avatars'
  and name ~ ('^' || (select auth.uid())::text || '/avatar\.(jpg|png|webp)$')
);

create policy "avatars: sostituisco solo la mia foto"
on storage.objects for update
to authenticated
using (
  bucket_id = 'avatars'
  and name ~ ('^' || (select auth.uid())::text || '/avatar\.(jpg|png|webp)$')
)
with check (
  bucket_id = 'avatars'
  and name ~ ('^' || (select auth.uid())::text || '/avatar\.(jpg|png|webp)$')
);
