# Fase 4 – Attività, Storico e allegati: piano di lavoro

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Obiettivo:** nella casa si possono:
1. creare, modificare, eliminare le **attività** e segnarle come fatte dalla casella di `RigaAttivita`;
2. allegare **foto** (fotocamera o galleria) e **PDF** a spese e attività;
3. collegare una spesa all'attività da cui nasce (es. "Riparare il rubinetto" ↔ "Idraulico, 120 €");
4. ritrovare spese pagate e attività fatte nello **Storico**, con ricerca per testo e filtri per tipo, categoria e periodo.

Dashboard ("Da fare"), scheda Attività, scheda Storico e la scelta "Attività" del `+` smettono di essere segnaposto.

**Architettura:**
- **Database:** tabella `tasks` (attività) e tabella `attachments` (allegati), con RLS per casa come quelle della Fase 2 (`private.my_home_id()`). La spesa ha una colonna `attivita_id`. Le chiavi esterne **composte** con `home_id` garantiscono che spesa, attività e allegato siano della stessa casa. I file stanno nel bucket **privato** `allegati`, in `<home_id>/<id_allegato>.<est>`, con policy per casa come il bucket `avatars`.
- **App:** come nella Fase 2, interfacce di repository (implementazione Supabase + fake nei test) e controller `ChangeNotifier`. Lo Storico non è una tabella: l'app legge spese pagate e attività fatte e le filtra con una funzione pura (`filtraStorico`), facile da testare.
- **File:** `image_picker` per fotocamera e galleria, `file_picker` per i PDF, `url_launcher` per aprire i PDF, `uuid` per l'id dell'allegato (serve al percorso prima del caricamento).

**Tecnologie:**
- Flutter 3.47.5, `supabase_flutter` **2.18.3** (la v2: la v3 è ancora dev)
- `image_picker` (già presente), `file_picker`, `url_launcher`, `uuid` (nuovi: versione stabile più recente, con supporto web)
- Supabase Postgres 17, Storage
- MCP Supabase (`execute_sql`, `apply_migration`, `get_advisors`)

**Spec:**
- [docs/specs/2026-11-27-assistente-casa-design.md](../specs/2026-11-27-assistente-casa-design.md): §4, §7.1 (permessi nella stessa fase), §7.3 (Attività, Allegato, Collegamento), §7.4 ("Completare non cancella"), §7.5 (schermate 4, 5, 6), §7.6 (fase 4).
- [docs/specs/2026-11-27-kit-ui-design.md](../specs/2026-11-27-kit-ui-design.md): §8.3 (`RigaAttivita`, "Da fare" con massimo 3 righe), §8.5 (`FilterChip`, `SearchBar`), §8.7 (`AnteprimaAllegato`, `PulsanteAggiungiAllegato`, `CollegamentoSpesaAttivita`, `DialogoConferma`), §9.

**Modo di lavorare:** per le Fasi 3 e 4 lo sviluppatore ha deciso di **andare avanti senza fermarsi** tra un passo e l'altro: niente conferme intermedie, si scrive solo se serve davvero. Esecuzione con superpowers:executing-plans in modalità **Native** + superpowers:test-driven-development, direttamente su `main`, **push dopo ogni task**. 👤 indica i passi dello sviluppatore. Per l'SQL si caricano prima le skill `supabase` e `supabase-postgres-best-practices`.

**La Fase 3 è in corso mentre si scrive questo piano:** i nomi presi dal suo codice (modello `Spesa`, repository delle spese, tabella delle spese, scheletro con `BarraCasa`, Dashboard) sono **ipotesi**. Il **Task 0** li rilegge dal codice e corregge il piano prima di cominciare.

## Decisioni di chi costruisce (da riportare nel messaggio finale)

1. **Nomi:** tabelle in inglese (`tasks`, `attachments`), come `homes`; colonne e testi in italiano.
2. **Stato dell'attività = `fatta_il`:** `null` vuol dire "da fare". Niente colonna `stato` separata, così i due valori non possono contraddirsi. *(Se la Fase 3 usa una colonna `stato` per le spese, il Task 0 allinea le attività alla stessa forma.)*
3. **`fatta_da` lo scrive il database** con un trigger (`auth.uid()` di chi segna "fatta"): l'app manda solo `fatta_il`.
4. **Collegamento:** la spesa ha `attivita_id` (al massimo un'attività); un'attività può avere **più** spese collegate. Se l'attività viene eliminata, la spesa resta e perde il collegamento (`on delete set null (attivita_id)`).
5. **Allegati:** una tabella sola, con `spesa_id` **oppure** `attivita_id` (esattamente uno). Si cancellano insieme alla spesa o all'attività. Ogni membro della casa può aggiungerli e toglierli. Limite di **10 MB**, solo JPEG, PNG, WebP e PDF. Le foto si riducono a **1600 px** di lato, qualità 80, prima del caricamento (niente trasformazioni d'immagine di Supabase: sono a pagamento).
6. **I file si tolgono dall'app**, perché Supabase non permette di cancellare direttamente da `storage.objects`. Ordine: si leggono i percorsi, si elimina la riga (gli allegati vanno via in cascata), poi si tolgono i file. Se l'ultimo passo fallisce resta solo un file orfano invisibile, mai un allegato "rotto".
7. **In "Nuova attività" o "Nuova spesa"** gli allegati scelti restano **in attesa** e si caricano subito dopo il salvataggio. In modifica si caricano subito.
8. **Toccando un allegato** si apre un foglio con "Apri" ed "Elimina" (uguale per foto e PDF, accessibile, senza gesti nascosti). Le foto si aprono dentro l'app; i PDF nel browser o nel visore del telefono (`url_launcher`).
9. **Il "dettaglio" è la pagina di modifica:** aprendo un'attività (anche dallo Storico) si vedono campi, stato, allegati e spese collegate; lo stesso per la spesa, con il modulo della Fase 3.
10. **"Fatta" dalla casella:** la riga sparisce subito e compare il messaggio "Attività fatta" con **"Annulla"**.
11. **Ordine delle attività aperte:** per scadenza crescente, quelle senza scadenza in fondo, a parità per data di creazione.
12. **Lunghezze:** titolo da 1 a 100 caratteri (senza spazi ai bordi), descrizione fino a 1000, nome del file fino a 120.
13. **Storico filtrato nell'app:** i dati di una casa sono pochi (qualche centinaio di righe l'anno). Ricerca senza maiuscole né accenti, in titolo e note/descrizione, con tutte le parole. Scegliendo una o più categorie le attività spariscono (non hanno categoria). Periodi: **Tutto** (iniziale), **Questo mese**, **Ultimi 3 mesi** (il mese corrente e i due prima, dal giorno 1), **Quest'anno**. Le voci sono raggruppate per mese, dalla più recente.
14. **Niente aggiornamenti in tempo reale** tra i due telefoni (è roba della Fase 7): le liste si ricaricano tirando giù e cambiando scheda.
15. **Prove:** in Chrome; fotocamera, galleria e permessi sull'emulatore Android `Pixel_9`, con `flutter run` di sviluppo. Niente APK, `.ipa` né release (decisione dello sviluppatore, spec §7.6): la prova sull'iPhone si fa quando la chiede lui.

## Vincoli globali

- **Sicurezza:**
  - RLS **attiva** su ogni tabella nuova; `GRANT` espliciti solo ad `authenticated`, `revoke all` da `public` e `anon`;
  - ogni funzione sta in `private` (se è `security definer`) o ha comunque `set search_path = ''`;
  - `auth.uid()` e `private.my_home_id()` nelle policy sempre dentro `(select …)`;
  - un indice per ogni chiave esterna;
  - `get_advisors(security)` senza errori, `get_advisors(performance)` valutato.
- **Migrazioni:** file in `supabase/migrations/`, test in `supabase/tests/` dentro `begin … rollback`. Si itera con `execute_sql` (migrazione + test in una transazione annullata) e si usa `apply_migration` **solo** con il test verde.
- **Kit UI:** si importa `lib/ui/kit.dart`. Niente `Color(0x…)` fuori da `lib/ui/colori.dart` e `lib/ui/categorie.dart` (c'è un test); colori da `CasaColori.of(context)`, misure da `lib/ui/tokens.dart`, formati da `lib/ui/formati.dart`. Nessun componente fatto "al volo" se il kit ne ha uno.
- **Testo fino a 1,5×** senza overflow: ogni schermata nuova ha un test a `TextScaler.linear(1.5)`. Aree da toccare ≥ 48×48. Icone senza testo con `tooltip` o `Semantics(label:)`.
- **Dati:** in `order()` sempre `ascending:` esplicito. Le date senza ora (`scadenza`) viaggiano come `'yyyy-MM-dd'`, mai con `toUtc()`. Nessun dato personale nella repo (anche i file di prova di foto e PDF stanno nello scratchpad).
- **Git:** repo pubblica. Prima di ogni push `git log -1 --format=%ae` deve dare l'email noreply (non stampare altre email). I commit finiscono con `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Si committano solo i file di questa fase.
- **Testi dell'interfaccia** (in aggiunta alla tabella della Fase 2):

  | Situazione | Testo |
  |---|---|
  | titolo dell'attività vuoto | "Inserisci il titolo dell'attività" |
  | titolo troppo lungo | "Massimo 100 caratteri" |
  | descrizione troppo lunga | "Massimo 1000 caratteri" |
  | file oltre 10 MB | "Il file è troppo grande (massimo 10 MB)" |
  | formato non ammesso | "Formato non supportato: scegli una foto o un PDF" |
  | PDF che non si apre | "Impossibile aprire il file" |
  | messaggi brevi | "Attività salvata", "Attività eliminata", "Attività fatta" (+ "Annulla"), "Allegato eliminato" |
  | dialogo di eliminazione | "Eliminare l'attività?" / "Verranno eliminati anche i suoi allegati." / "Elimina"; "Eliminare l'allegato?" / "Elimina" |
  | stati vuoti | "Nessuna attività da fare" (+ "Aggiungi attività"); Dashboard: "Niente da fare"; Storico: "Lo storico è vuoto" / "Qui trovi le spese pagate e le attività fatte."; "Nessun risultato" (+ "Togli i filtri") |

## Possibili problemi da controllare

1. **Doppio tocco** su "Salva", sulla casella o su "Aggiungi": una sola richiesta, perché il controller ignora le chiamate mentre è `occupato`. Test nei Task 4, 5 e 7.
2. **File non adatto:** una foto HEIC, un `.docx` o un PDF da 12 MB devono dare subito il messaggio giusto, senza caricare niente; se è il server a rifiutare (413), lo stesso messaggio. Test nei Task 3 e 6.
3. **La rete cade a metà:** l'attività nuova è salvata, ma uno dei due allegati in attesa non si carica. L'attività resta salvata, la pagina resta aperta (ora in modifica) con l'errore sotto gli allegati, e al nuovo "Salva" si carica **solo** quello mancante, senza doppioni. Test nei Task 4 e 7.
4. **Casella toccata per sbaglio:** "Annulla" nel messaggio riporta l'attività tra quelle aperte, nello stesso posto. Test nei Task 5 e 8.
5. **Ricerca e filtri:** "  RUBINETTO " trova "Riparare il rubinetto", "attivita" trova "attività"; una combinazione che non dà niente (categoria Luce + tipo Attività) mostra "Nessun risultato" con "Togli i filtri", non una pagina vuota. Test nel Task 10.

**Rischi accettati** (da riportare tra i "Deferred minors"): su Android, se il sistema chiude l'app mentre la fotocamera è aperta, la foto si perde (`retrieveLostData` non gestito); se una casa viene cancellata, i suoi file restano nel bucket.

---

### Task 0: Allineamento con il codice della Fase 3

**File:**
- Modifica: questo piano.

- [ ] **Passo 1: punto di partenza** (solo dopo il via della sessione che ha avviato la Fase 4)
  - `git pull --ff-only`, poi `git status --porcelain` → vuoto (se ci sono modifiche non nostre, fermarsi e chiedere con `SendMessage`);
  - `flutter test` e `flutter analyze` → tutto verde;
  - `"/c/Program Files/GitHub CLI/gh.exe" run list --branch main -L 1` → l'ultima CI è verde.
- [x] **Passo 2: leggere la Fase 3:** il suo piano in `docs/plans/`, le sue migrazioni (dopo `20261127120200`), il codice nuovo in `lib/` e `test/fakes.dart`. Compilare la tabella:

  | Nome ipotizzato in questo piano | Nome vero nella Fase 3 |
  |---|---|
  | tabella `public.expenses` e colonne | `expenses`: `id`, `home_id`, `titolo` (max 80), `importo`, `categoria`, `scadenza`, `importo_variabile`, `importo_stimato`, `note` (max 500), `pagata_il`, `pagata_da`, `creata_da`, `creata_il`; `attivita_id` non esiste ancora |
  | chiave composta per spese della stessa casa | Non esiste `unique (id, home_id)`; aggiungerlo alla migrazione Attività prima della FK composta |
  | stato della spesa | `pagata_il` nullo = da pagare, valorizzato = pagata |
  | modello `Spesa` | `lib/spese/spesa.dart`: contiene le colonne sopra utili al client; include anche `scadenza`, `importoVariabile`, `importoStimato`; manca `home_id` e manca `attivitaId` |
  | `SpeseRepository` / `SupabaseSpeseRepository` | `daPagare()`, `crea(homeId, bozza)`, `modifica`, `elimina`, `segnaPagata`, `annullaPagata`; manca la lettura delle spese pagate, da aggiungere per lo Storico |
  | modulo della spesa | `ModificaSpesaPage({required SpeseController controller, Spesa? spesa})` in `lib/spese/modifica_spesa_page.dart` |
  | scheletro con `BarraCasa` e i segnaposto | `SchermataPrincipale`, enum `SchedaCasa`; `InArrivo(scheda: SchedaCasa.attivita/storico)` |
  | `+` e scelta Attività | `mostraFoglioScelta(context)` in `lib/ui/navigazione/foglio_scelta.dart`; `SceltaAggiunta.attivita` esiste e porta al segnaposto |
  | Dashboard e "Da fare" | `DashboardPage` in `lib/dashboard/dashboard_page.dart`; mostra `InArrivo` sotto "Da fare" |
  | nomi dei membri per "Pagata da …" | `OnboardingController` espone il solo profilo corrente; per altri membri non esiste ancora una mappa id → nome (lo Storico userà i nomi disponibili, con ripiego neutro per gli altri) |
  | passaggio di repository e controller | `SchermataPrincipale` riceve `SpeseRepository` e costruisce/condivide `SpeseController`; aggiungerà repository e controller di Attività/Allegati/Storico nello stesso punto |
  | formato date `'yyyy-MM-dd'` | helper privato `_data` in `lib/spese/spesa.dart`; non passare date `date` da `toUtc()` |
  | spazio in fondo alle liste | `paddingScheda(context)` in `lib/principale/in_arrivo.dart`, già usato dalle liste sotto la barra flottante |
  | formati mese/anno e data breve | `formattaMeseAnno` e `formattaDataBreve` esistono già in `lib/ui/formati.dart`; non aggiungere doppioni |
  | timestamp migrazione e versione | ultima migrazione `20261128120000_expenses.sql`; versione `0.3.0+3` |

- [x] **Passo 3: correggere il piano.** Nomi allineati a `ModificaSpesaPage`, `SchermataPrincipale` e allo schema reale. `formattaMeseAnno` e il suo test sono già presenti, quindi il Task 10 non li ricrea. La migrazione Fase 4 parte da `20261128130000` (dopo `20261128120000_expenses.sql`). Gli insert nei test SQL devono fornire `home_id`, `titolo`, `importo`, `categoria`, `scadenza`; il resto ha default o è nullable.
- [x] **Passo 4: commit** `docs: piano della Fase 4 allineato al codice della Fase 3` e push (commit `a90941c`).

---

### Task 1: Attività e collegamento con le spese (TDD con test SQL)

**File:**
- Test: `supabase/tests/attivita_test.sql`
- Crea: `supabase/migrations/20261128130000_attivita.sql`

**Interfacce:**
- `public.tasks`:
  - `id uuid primary key default gen_random_uuid()`
  - `home_id uuid not null default private.my_home_id() references public.homes (id) on delete cascade`
  - `titolo text not null check (char_length(titolo) between 1 and 100 and titolo = btrim(titolo))`
  - `descrizione text check (descrizione is null or char_length(descrizione) <= 1000)`
  - `scadenza date`
  - `fatta_il timestamptz`, `fatta_da uuid references auth.users (id) on delete set null`
  - `creata_da uuid default auth.uid() references auth.users (id) on delete set null`, `creata_il timestamptz not null default now()`
  - `unique (id, home_id)` (serve alle chiavi esterne composte)
- Indici: `(home_id, fatta_il)`, `(fatta_da)`, `(creata_da)`.
- Trigger `before insert or update of fatta_il` con `private.tasks_imposta_fatta_da()` (`set search_path = ''`, execute revocato a tutti):
  - `fatta_il` null → `fatta_da := null`;
  - `fatta_il` non null e (insert oppure prima era null) → `fatta_da := auth.uid()`, qualunque valore mandi l'app.
- Policy `to authenticated` per select, insert, update (`using` + `with check`) e delete: `home_id = (select private.my_home_id())`.
- Grant: `select, insert, update, delete` ad `authenticated`; niente a `public` e `anon`.
- Spese: `add column attivita_id uuid`; `foreign key (attivita_id, home_id) references public.tasks (id, home_id) on delete set null (attivita_id)`; indice su `(attivita_id)`.

- [ ] **Passo 1: scrivere il test** con la stessa struttura di `avatars_test.sql` (utenti A e B nella stessa casa, C in un'altra; blocchi `do $$ … raise exception 'FAIL n: …'`; alla fine `select 'OK'`). Casi:
  1. A inserisce un'attività **senza** `home_id` → `home_id` è la casa di A, `creata_da` = A, `fatta_il` null.
  2. B la vede e cambia il titolo → 1 riga.
  3. B la segna fatta mandando anche `fatta_da` = A → `fatta_da` = B.
  4. A la riapre (`fatta_il = null`) → `fatta_da` null.
  5. C non la vede; `update` e `delete` di C → 0 righe.
  6. C inserisce con il `home_id` della casa di A → `insufficient_privilege`.
  7. Titolo `'   '`, titolo di 101 caratteri, descrizione di 1001 → `check_violation`.
  8. A crea una spesa collegata alla sua attività → ok; C crea nella sua casa una spesa con `attivita_id` = attività di A → `foreign_key_violation`.
  9. A elimina l'attività → la spesa resta, con `attivita_id` null.
  10. `anon` legge `tasks` → `insufficient_privilege`.
- [ ] **Passo 2:** `execute_sql` con il test → fallisce (`relation "public.tasks" does not exist`).
- [ ] **Passo 3:** scrivere la migrazione.
- [ ] **Passo 4:** `execute_sql` con `begin; <migrazione>; <test senza begin/rollback>; rollback;` → `OK`.
- [ ] **Passo 5:** `apply_migration` con nome `attivita`, poi il test → `OK`.
- [ ] **Passo 6:** `get_advisors(security)` → nessun errore; `get_advisors(performance)` → nessun indice mancante sulle tabelle nuove.
- [ ] **Passo 7: commit** `feat(db): attività con RLS per casa e collegamento con le spese` e push.

---

### Task 2: Allegati: tabella e bucket privato (TDD con test SQL)

**File:**
- Test: `supabase/tests/allegati_test.sql`
- Crea: `supabase/migrations/20261128130100_allegati.sql`

**Interfacce:**
- Spese: `unique (id, home_id)` (se la Fase 3 non l'ha già).
- `public.attachments`:
  - `id uuid primary key default gen_random_uuid()` (l'app lo manda: serve al percorso)
  - `home_id uuid not null default private.my_home_id() references public.homes (id) on delete cascade`
  - `spesa_id uuid`, `attivita_id uuid`, con `check (num_nonnulls(spesa_id, attivita_id) = 1)`
  - `foreign key (spesa_id, home_id) references public.expenses (id, home_id) on delete cascade` e `foreign key (attivita_id, home_id) references public.tasks (id, home_id) on delete cascade`
  - `path text not null unique check (path ~ ('^' || home_id::text || '/' || id::text || '\.(jpg|png|webp|pdf)$'))`
  - `nome_file text not null check (char_length(nome_file) between 1 and 120)`
  - `tipo_mime text not null check (tipo_mime in ('image/jpeg', 'image/png', 'image/webp', 'application/pdf'))`
  - `dimensione integer not null check (dimensione between 1 and 10485760)`
  - `caricato_da uuid default auth.uid() references auth.users (id) on delete set null`, `caricato_il timestamptz not null default now()`
- Indici: `(spesa_id)`, `(attivita_id)`, `(home_id)`, `(caricato_da)`.
- Policy `to authenticated` per select, insert e delete con `home_id = (select private.my_home_id())`. **Niente update:** un allegato non si modifica, si toglie e se ne aggiunge un altro.
- Grant: `select, insert, delete` ad `authenticated`.
- Bucket `allegati`: `public = false`, `file_size_limit = 10485760`, `allowed_mime_types = {image/jpeg, image/png, image/webp, application/pdf}`.
- Policy su `storage.objects` con `bucket_id = 'allegati'`:
  - insert: `name ~ ('^' || (select private.my_home_id())::text || '/[0-9a-f-]{36}\.(jpg|png|webp|pdf)$')`;
  - select e delete: `(storage.foldername(name))[1] = (select private.my_home_id())::text`;
  - niente update.

- [ ] **Passo 1: scrivere il test** (A e B nella stessa casa, C in un'altra; l'attività e la spesa di A create all'inizio). Casi:
  1. A carica `<casaA>/<uuid>.jpg` nello storage e inserisce la riga per la sua attività → ok.
  2. A carica in `<casaC>/<uuid>.jpg`, in `<casaA>/foto.jpg`, in `<casaA>/x/<uuid>.jpg` o un `.exe` → errore.
  3. Riga con `spesa_id` **e** `attivita_id`, oppure con nessuno dei due → `check_violation`.
  4. Riga con un `path` che non corrisponde a casa e id → `check_violation`.
  5. `dimensione = 10485761` oppure `tipo_mime = 'image/heic'` → `check_violation`.
  6. B vede riga e file, elimina la riga → 1, elimina il file → 1 (se il trigger di protezione di Supabase blocca il `delete` diretto, nel test si usa `set local storage.allow_delete_query = 'true'`).
  7. C non vede riga né file; il suo `delete` → 0 righe; C inserisce una riga per l'attività di A con il `home_id` di C → `foreign_key_violation`, con il `home_id` di A → `insufficient_privilege`.
  8. A elimina l'attività → le righe dei suoi allegati spariscono.
  9. Un allegato della spesa di A → ok; eliminando la spesa la riga sparisce.
  10. Il bucket è privato, 10 MB, con esattamente i 4 tipi.
- [ ] **Passo 2:** il test fallisce (`relation "public.attachments" does not exist`).
- [ ] **Passo 3:** scrivere la migrazione.
- [ ] **Passo 4:** `begin; <migrazione>; <test>; rollback;` → `OK`.
- [ ] **Passo 5:** `apply_migration` con nome `allegati`, poi il test → `OK`, poi gli advisor come nel Task 1.
- [ ] **Passo 6: commit** `feat(db): allegati di spese e attività con bucket privato per casa` e push.

---

### Task 3: Modelli, validatori ed errori

**File:**
- Crea: `lib/attivita/attivita.dart`, `lib/allegati/allegato.dart`, `lib/allegati/file_scelto.dart`
- Modifica: `lib/core/validators.dart`, `lib/core/app_exception.dart`, `lib/core/supabase_errors.dart`
- Test: `test/attivita/attivita_test.dart`, `test/allegati/file_scelto_test.dart`, `test/allegati/allegato_test.dart`, più casi nuovi in `test/core/validators_test.dart` e `test/core/supabase_errors_test.dart`

**Interfacce:**
- `class Attivita { const Attivita({required this.id, required this.titolo, this.descrizione, this.scadenza, this.fattaIl, this.fattaDa, required this.creataIl}); final String id; final String titolo; final String? descrizione; final DateTime? scadenza; final DateTime? fattaIl; final String? fattaDa; final DateTime creataIl; bool get fatta; factory Attivita.fromJson(Map<String, dynamic> json); }`
  - `scadenza` letta come data locale senza ora; `fatta_il` e `creata_il` con `.toLocal()`.
- `enum TipoProprietario { spesa('spesa_id'), attivita('attivita_id'); final String colonna; }`
- `class Allegato { const Allegato({required this.id, required this.path, required this.nomeFile, required this.tipoMime, required this.dimensione, required this.caricatoIl}); bool get pdf; factory Allegato.fromJson(Map<String, dynamic> json); }`
- `const dimensioneMassimaAllegato = 10 * 1024 * 1024;`
- `class FileScelto { const FileScelto({required this.byte, required this.nome, required this.tipoMime}); final Uint8List byte; final String nome; final String tipoMime; String get estensione; static FileScelto daFile({required Uint8List byte, required String nome}); }`
  - estensioni ammesse (senza maiuscole): `jpg`/`jpeg` → `image/jpeg` (estensione `jpg`), `png`, `webp`, `pdf`;
  - altrimenti lancia `AppException.formatoNonSupportato`; oltre `dimensioneMassimaAllegato` lancia `AppException.fileTroppoGrande`;
  - il nome si accorcia a 120 caratteri tenendo l'estensione.
- `String? validaTitoloAttivita(String? v)` e `String? validaDescrizione(String? v)`, con i testi della tabella.
- `AppException.fileTroppoGrande` e `AppException.formatoNonSupportato`.
- `traduciErrori`: `StorageException` con `statusCode` `'413'` → `fileTroppoGrande`, `'415'` → `formatoNonSupportato`, altrimenti `generico` come prima.

- [x] **Passo 1: test.**
  - `Attivita.fromJson({..., 'scadenza': '2026-12-01', 'fatta_il': null})` → `scadenza == DateTime(2026, 12, 1)`, `fatta == false`; con `fatta_il` → `fatta == true`.
  - `FileScelto.daFile(nome: 'Fattura.PDF', ...)` → `application/pdf`; `'foto.jpeg'` → estensione `jpg`; `'foto.heic'` → `formatoNonSupportato`; 10 MB + 1 byte → `fileTroppoGrande`; un nome di 200 caratteri → 120 e finisce con `.pdf`.
  - `Allegato.fromJson` con `application/pdf` → `pdf == true`.
  - Validatori: un caso per ogni testo; `'  Rubinetto  '` è valido.
  - `traduciErrori` con `StorageException('…', statusCode: '413')` → "Il file è troppo grande (massimo 10 MB)".
- [x] **Passo 2:** `flutter test test/attivita test/allegati test/core` → FAIL sui tipi e i messaggi mancanti.
- [x] **Passo 3:** implementare.
- [x] **Passo 4:** `flutter test test/attivita test/allegati test/core` e `flutter analyze` → verdi.
- [x] **Passo 5: commit** `feat: modelli di attività e allegati, validatori ed errori` e push (commit `13f3c35`).

---

### Task 4: Repository e controller degli allegati

**File:**
- Crea: `lib/allegati/allegati_repository.dart` (interfaccia + `SupabaseAllegatiRepository`), `lib/allegati/allegati_controller.dart`, `lib/allegati/sceglitore_file.dart`
- Modifica: `pubspec.yaml` (`flutter pub add file_picker uuid`), `test/fakes.dart`
- Test: `test/allegati/allegati_controller_test.dart`

**Interfacce:**
- ```dart
  abstract interface class AllegatiRepository {
    Future<List<Allegato>> di(TipoProprietario tipo, String proprietarioId); // dal più vecchio
    Future<Allegato> carica(TipoProprietario tipo, String proprietarioId, FileScelto file);
    Future<void> elimina(Allegato allegato);
    /// Legge i percorsi, chiama [eliminaRiga] (gli allegati vanno via in
    /// cascata), poi toglie i file. Gli errori dell'ultimo passo si ignorano.
    Future<void> eliminaCon(TipoProprietario tipo, String proprietarioId, Future<void> Function() eliminaRiga);
    Future<Map<String, String>> urlFirmati(List<String> paths); // validi 1 ora
  }
  ```
- `SupabaseAllegatiRepository(SupabaseClient client, {required String homeId, String Function()? nuovoId})` (`nuovoId` di default `const Uuid().v4`):
  - `carica`: percorso `<homeId>/<id>.<estensione>`, `uploadBinary` con `contentType`, poi `insert` della riga con `id`, `path`, `nome_file`, `tipo_mime`, `dimensione` e la colonna del proprietario; se l'`insert` fallisce prova a togliere il file e rilancia l'errore;
  - `elimina`: prima la riga, poi il file (senza far fallire se il file non si toglie);
  - tutto dentro `traduciErrori`.
- ```dart
  enum FonteAllegato { fotocamera, galleria, pdf }
  abstract interface class SceglitoreFile { Future<FileScelto?> scegli(FonteAllegato fonte); }
  class SceglitoreFileReale implements SceglitoreFile { ... }
  ```
  - fotocamera e galleria: `ImagePicker().pickImage(source: …, maxWidth: 1600, maxHeight: 1600, imageQuality: 80)`;
  - PDF: `FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf'], withData: true)` (i byte servono anche sul web);
  - il risultato passa da `FileScelto.daFile`; `null` se l'utente annulla.
- ```dart
  class AllegatiController extends ChangeNotifier {
    AllegatiController({required AllegatiRepository repository, required TipoProprietario tipo, String? proprietarioId});
    List<Allegato> get salvati;
    List<FileScelto> get inAttesa;
    Map<String, String> get miniature; // id dell'allegato → URL firmato, solo foto
    bool get occupato;
    String? get errore;
    Future<void> carica();                  // senza proprietario non fa niente
    Future<void> aggiungi(FileScelto file); // senza proprietario: in attesa; con: carica subito
    void togliInAttesa(FileScelto file);
    Future<bool> elimina(Allegato allegato);
    Future<bool> collegaA(String proprietarioId); // carica gli inAttesa uno alla volta; true se tutti caricati
    Future<String?> url(Allegato allegato);
  }
  ```
  Mentre è `occupato` le altre chiamate si ignorano. Un errore va in `errore` (il messaggio dell'`AppException`) e non lancia. In `collegaA` un file caricato esce subito da `inAttesa`, quindi un secondo tentativo non lo ricarica.

- [ ] **Passo 1: fake** in `test/fakes.dart`: `FakeAllegatiRepository` (allegati in memoria, contatori, `errore`, `erroreAlCaricamentoNumero` per far fallire solo l'n-esimo caricamento, `attesa`, lista `ordine` delle operazioni) e `FakeSceglitoreFile` (restituisce o lancia ciò che il test sceglie).
- [ ] **Passo 2: test**, uno per caso:
  - `carica senza proprietario → nessuna chiamata, liste vuote`
  - `aggiungi senza proprietario → in attesa, carica non chiamato`
  - `aggiungi con proprietario → caricato una volta, compare in salvati`
  - `aggiungi due volte di fila mentre occupato → una sola chiamata` (Possibili problemi 1)
  - `collegaA con 2 in attesa e il secondo che fallisce → 1 salvato, 1 in attesa, errore "Nessuna connessione", false` e poi `collegaA di nuovo → carica solo il secondo, true` (Possibili problemi 3)
  - `elimina → repository.elimina chiamato, sparisce da salvati`
  - `carica → urlFirmati chiamato solo con i percorsi delle foto`
- [ ] **Passo 3:** FAIL.
- [ ] **Passo 4:** implementare (`flutter pub add file_picker uuid`). `SupabaseAllegatiRepository` e `SceglitoreFileReale` non hanno test unitari: si provano nel Task 11.
- [ ] **Passo 5:** `flutter test` e `flutter analyze` → verdi.
- [ ] **Passo 6: commit** `feat: repository e controller degli allegati` e push.

---

### Task 5: Repository e controller delle attività

**File:**
- Crea: `lib/attivita/attivita_repository.dart` (interfaccia + `SupabaseAttivitaRepository`), `lib/attivita/attivita_controller.dart`
- Modifica: `test/fakes.dart`
- Test: `test/attivita/attivita_controller_test.dart`

**Interfacce:**
- ```dart
  abstract interface class AttivitaRepository {
    Future<List<Attivita>> aperte(); // decisione 11
    Future<List<Attivita>> fatte();  // fatta_il decrescente
    Future<Attivita> salva({String? id, required String titolo, String? descrizione, DateTime? scadenza}); // id null = nuova
    Future<Attivita> segnaFatta(String id, {required bool fatta});
    Future<void> elimina(String id);
  }
  ```
  - Supabase, tabella `tasks`: `aperte` con `.isFilter('fatta_il', null).order('scadenza', ascending: true, nullsFirst: false).order('creata_il', ascending: true)`; `segnaFatta` manda solo `fatta_il` (ora attuale in UTC, oppure null); `salva` manda `descrizione` vuota come null e `scadenza` come `'yyyy-MM-dd'`.
- ```dart
  class AttivitaController extends ChangeNotifier {
    AttivitaController({required AttivitaRepository repository, required AllegatiRepository allegati});
    List<Attivita> get aperte;
    bool get caricamento;
    bool get occupato;
    String? get errore;
    Future<void> carica();
    Future<Attivita?> salva({String? id, required String titolo, String? descrizione, DateTime? scadenza}); // null se errore
    Future<bool> segnaFatta(Attivita attivita);   // la toglie subito; se fallisce la rimette
    Future<bool> annullaFatta(Attivita attivita); // di nuovo aperta, al suo posto
    Future<bool> riapri(Attivita attivita);       // dal dettaglio di un'attività fatta
    Future<bool> elimina(Attivita attivita);      // allegati.eliminaCon(TipoProprietario.attivita, id, () => repository.elimina(id))
  }
  ```
  `aperte` resta sempre nell'ordine della decisione 11 (anche dopo `salva` e `annullaFatta`).

- [ ] **Passo 1: fake** `FakeAttivitaRepository` (come gli altri: stato in memoria, contatori, `errore`, `attesa`).
- [ ] **Passo 2: test:**
  - `carica → aperte dal repository`; `carica con errore → errore, lista vuota, caricamento false`
  - `salva nuova → repository.salva con id null; compare in aperte prima di quella senza scadenza`
  - `salva due volte di fila → una sola chiamata` (Possibili problemi 1)
  - `segnaFatta → tolta da aperte prima che il repository risponda`; `segnaFatta con errore → torna al suo posto, errore`
  - `annullaFatta → di nuovo in aperte, nello stesso posto` (Possibili problemi 4)
  - `elimina → eliminaCon chiamato con TipoProprietario.attivita e l'id, repository.elimina chiamato dentro, tolta da aperte`
- [ ] **Passo 3:** FAIL.
- [ ] **Passo 4:** implementare.
- [ ] **Passo 5:** `flutter test` e `flutter analyze` → verdi.
- [ ] **Passo 6: commit** `feat: repository e controller delle attività` e push.

---

### Task 6: Allegati nell'interfaccia e permessi di iOS e Android

**File:**
- Crea: `lib/allegati/sezione_allegati.dart`, `lib/allegati/scelta_fonte.dart`, `lib/allegati/visore_foto.dart`
- Modifica: `pubspec.yaml` (`flutter pub add url_launcher`), `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml`
- Test: `test/allegati/sezione_allegati_test.dart`, `test/piattaforme_test.dart`

**Interfacce:**
- `Future<FonteAllegato?> mostraSceltaFonte(BuildContext context)`: foglio dal basso come `FoglioScelta`, con "Scatta una foto" (`photo_camera_rounded`), "Scegli dalla galleria" (`photo_library_rounded`) e "Scegli un PDF" (`picture_as_pdf_rounded`).
- `typedef ApriUrl = Future<bool> Function(Uri url);` con `Future<bool> apriUrlEsterno(Uri url)` → `launchUrl(url, mode: LaunchMode.externalApplication)`.
- `VisoreFotoPage({required String url, required String nome})`: `IntestazioneCasa` con il nome e la foto in un `InteractiveViewer`.
- `SezioneAllegati({required AllegatiController controller, required SceglitoreFile sceglitore, ApriUrl apriUrl = apriUrlEsterno})`:
  - etichetta "Allegati", poi un `Wrap` (spazi `Spazi.s`) con un'`AnteprimaAllegato` per ogni allegato salvato (foto con `NetworkImage(miniature[id])`) e in attesa (foto con `MemoryImage`), e il `PulsanteAggiungiAllegato`; mentre è `occupato`, un indicatore nel riquadro di 72 px; sotto, `controller.errore`;
  - "Aggiungi" → `mostraSceltaFonte` → `sceglitore.scegli` → `controller.aggiungi`; un'`AppException` del sceglitore diventa un messaggio breve con il suo testo;
  - toccando un allegato salvato: foglio con il nome del file, "Apri" (`open_in_new_rounded`) ed "Elimina" (`delete_rounded`, in `erroreTesto`). "Apri" → foto in `VisoreFotoPage`, PDF con `apriUrl` (se restituisce false: "Impossibile aprire il file"). "Elimina" → `mostraDialogoConferma` ("Eliminare l'allegato?", "Elimina", distruttivo) → `controller.elimina` → "Allegato eliminato";
  - toccando un allegato in attesa: foglio con il solo "Togli".
- **Permessi** (spec §7.1, nella stessa fase):
  - `Info.plist`: `NSCameraUsageDescription` = "Serve per fotografare ricevute e fatture."; `NSPhotoLibraryUsageDescription` diventa "Serve per scegliere la foto del profilo e le foto di ricevute e fatture.";
  - `AndroidManifest.xml`, dentro `<queries>`: `<intent><action android:name="android.media.action.IMAGE_CAPTURE"/></intent>` e `<intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>`. **Niente** `android.permission.CAMERA`: `image_picker` usa l'app Fotocamera, e dichiararlo obbligherebbe a chiedere il permesso a runtime. Il Photo Picker e `file_picker` non chiedono permessi.

- [ ] **Passo 1: test.**
  - `piattaforme_test.dart` (legge i file come `valori_a_mano_test.dart`): `Info.plist` contiene le due chiavi con i testi sopra; il manifest contiene `android.media.action.IMAGE_CAPTURE` e **non** contiene `android.permission.CAMERA`.
  - `SezioneAllegati`, con il controller sopra `FakeAllegatiRepository`:
    - mostra il nome di un PDF salvato e il pulsante "Aggiungi allegato";
    - "Aggiungi" → si vedono le tre scelte; "Scegli un PDF" → `carica` chiamato una volta;
    - il sceglitore lancia `fileTroppoGrande` → compare "Il file è troppo grande (massimo 10 MB)" e `carica` non viene chiamato (Possibili problemi 2);
    - tocco sul PDF → "Apri" → `apriUrl` chiamato con l'URL firmato; `apriUrl` che restituisce false → "Impossibile aprire il file";
    - tocco → "Elimina" → dialogo → "Elimina" → `elimina` chiamato e "Allegato eliminato";
    - con 6 allegati e testo a 1,5× nessun overflow.
- [ ] **Passo 2:** FAIL.
- [ ] **Passo 3:** implementare (`flutter pub add url_launcher`), poi i permessi.
- [ ] **Passo 4:** `flutter test` e `flutter analyze` → verdi.
- [ ] **Passo 5: commit** `feat: allegati nell'interfaccia e permessi di fotocamera e galleria` e push.

---

### Task 7: Aggiungi / Modifica attività

**File:**
- Crea: `lib/attivita/attivita_form_page.dart`
- Test: `test/attivita/attivita_form_page_test.dart`

**Interfacce:**
- `AttivitaFormPage({super.key, required AttivitaController controller, required AllegatiRepository allegati, required SceglitoreFile sceglitore, Attivita? attivita, Map<String, String> nomiMembri = const {}})`:
  - `IntestazioneCasa` con titolo "Nuova attività" o "Attività"; in modifica, a destra, il cestino (tooltip "Elimina attività");
  - campi "Titolo" (chiave `attivita-titolo`, `validaTitoloAttivita`), "Descrizione" (chiave `attivita-descrizione`, da 2 a 5 righe, `validaDescrizione`), "Scadenza": il valore (`formattaDataLunga`, oppure "Nessuna") apre `scegliData`; se c'è, un `TextButton` "Togli";
  - `SezioneAllegati` con un `AllegatiController` creato nella pagina (`TipoProprietario.attivita`, `attivita?.id`) e chiuso nel `dispose`;
  - in modifica: se fatta, "Fatta il {data lunga} da {nome}" in `successo` e il pulsante "Segna come da fare" (`controller.riapri`); se aperta, "Segna come fatta";
  - in fondo il `FilledButton` "Salva" (chiave `attivita-salva`) con `EtichettaPulsante`, disabilitato quando `occupato`.
- **Salva:** valida → `controller.salva` con titolo e descrizione senza spazi ai bordi → se era nuova, `allegati.collegaA(nuova.id)`. Se tutto va bene: indietro e "Attività salvata". Se un allegato non si carica, la pagina resta aperta **in modifica** della nuova attività (titolo "Attività"), con l'errore sotto gli allegati; un nuovo "Salva" aggiorna l'attività e riprova solo gli allegati in attesa.
- **Elimina:** `mostraDialogoConferma` ("Eliminare l'attività?", "Verranno eliminati anche i suoi allegati.", "Elimina", distruttivo) → `controller.elimina` → indietro e "Attività eliminata".

- [ ] **Passo 1: test:**
  - nuova, titolo vuoto → "Inserisci il titolo dell'attività" e `salva` non chiamato;
  - `'  Riparare il rubinetto '` + scadenza 1 dicembre → `salva(titolo: 'Riparare il rubinetto', scadenza: DateTime(2026, 12, 1))` una volta, anche con doppio tocco (Possibili problemi 1);
  - un PDF in attesa → dopo "Salva", `carica` chiamato con l'id della nuova attività;
  - il caricamento fallisce → la pagina resta con titolo "Attività" e l'errore; secondo "Salva" → un solo caricamento in più, poi la pagina si chiude (Possibili problemi 3);
  - modifica: campi già compilati; un'attività fatta mostra "Fatta il 3 novembre 2026 da Luca" e "Segna come da fare";
  - cestino → dialogo → "Elimina" → `eliminaCon` chiamato e la pagina si chiude;
  - testo a 1,5× senza overflow.
- [ ] **Passo 2:** FAIL.
- [ ] **Passo 3:** implementare.
- [ ] **Passo 4:** `flutter test` e `flutter analyze` → verdi.
- [ ] **Passo 5: commit** `feat: aggiungi e modifica attività con allegati` e push.

---

### Task 8: Scheda Attività, "Da fare" nella Dashboard e `+` Attività

**File:**
- Crea: `lib/attivita/attivita_page.dart`
- Modifica: lo scheletro, la Dashboard e il punto in cui si creano repository e controller (nomi dal Task 0)
- Test: `test/attivita/attivita_page_test.dart`, più casi nei test dello scheletro e della Dashboard della Fase 3

**Interfacce:**
- `AttivitaPage({super.key, required AttivitaController controller, required void Function(Attivita? attivita) onApri})`:
  - titolo "Attività" (`headlineSmall`), `RefreshIndicator` → `carica`;
  - in caricamento senza dati: 3 `Scheletro`; errore senza dati: il messaggio e "Riprova"; lista vuota: `StatoVuoto` con `task_alt_rounded`, "Nessuna attività da fare" e "Aggiungi attività" → `onApri(null)`;
  - una `RigaAttivita` per attività: casella → `segnaFatta` e il messaggio "Attività fatta" con l'azione "Annulla" → `annullaFatta`; tocco sulla riga → `onApri(attivita)`;
  - spazio in fondo per la barra che galleggia, come le schede della Fase 3.
- Dashboard: sezione "Da fare" con `IntestazioneSezione` (azione "{n} ›" solo se n > 0, che apre la scheda Attività) e al massimo **3** `RigaAttivita` (stessa casella e stesso "Annulla"); senza attività, "Niente da fare" in `bodySmall`.
- Scheletro: la scheda Attività mostra `AttivitaPage`; `SceltaAggiunta.attivita` del `+` apre `AttivitaFormPage` nuova; `onApri` apre `AttivitaFormPage` con l'attività. Un solo `AttivitaController`, creato insieme agli altri e condiviso da Dashboard e scheda; `carica()` all'avvio e quando si apre la scheda Attività.

- [ ] **Passo 1: test:**
  - `AttivitaPage` mostra i titoli; lista vuota → "Nessuna attività da fare"; errore → "Riprova";
  - casella → la riga sparisce, compare "Attività fatta", "Annulla" → la riga torna (Possibili problemi 4);
  - Dashboard con 5 attività aperte → 3 righe e "5 ›"; tocco su "5 ›" → si vede la scheda Attività;
  - `+` → "Attività" → si vede "Nuova attività";
  - `AttivitaPage` con titoli lunghi e testo a 1,5× senza overflow.
- [ ] **Passo 2:** FAIL.
- [ ] **Passo 3:** implementare.
- [ ] **Passo 4:** `flutter test` e `flutter analyze` → verdi.
- [ ] **Passo 5: commit** `feat: scheda Attività, "Da fare" nella Dashboard e + Attività` e push.

---

### Task 9: Collegamento spesa ↔ attività e allegati delle spese

**File:**
- Crea: `lib/collegamento/scegli_attivita.dart`
- Modifica: modello `Spesa`, `SpeseRepository` e la sua implementazione, `ModificaSpesaPage`, `lib/attivita/attivita_form_page.dart`, `test/fakes.dart`
- Test: `test/collegamento/scegli_attivita_test.dart`, più casi nei test di `ModificaSpesaPage` e `AttivitaFormPage`

**Interfacce:**
- `Spesa` + `final String? attivitaId` (letto da `attivita_id`, mandato nel salvataggio).
- `SpeseRepository` + `Future<List<Spesa>> collegateA(String attivitaId)` (ordinate per scadenza crescente) e, se la Fase 3 non ce l'ha, `Future<List<Spesa>> pagate()` (`pagata_il` decrescente, serve allo Storico).
- `Future<({Attivita? attivita})?> scegliAttivita(BuildContext context, {required List<Attivita> attivita})`: foglio "Collega a un'attività" con "Nessuna" in cima, poi le aperte e poi le fatte (con "Fatta" sotto il titolo). Restituisce `(attivita: null)` per "Nessuna" e `null` se si chiude il foglio.
- `ModificaSpesaPage` (aggiungere parametro opzionale `Attivita? attivitaIniziale`):
  - + parametro `Attivita? attivitaIniziale`;
  - riga "Attività collegata": se c'è, `CollegamentoSpesaAttivita` (apre `AttivitaFormPage`) e "Cambia"; altrimenti un `OutlinedButton` con `link_rounded` "Collega a un'attività". La lista viene da `aperte()` + `fatte()`;
  - `SezioneAllegati` con `TipoProprietario.spesa`, con gli allegati in attesa caricati dopo il primo salvataggio come nel Task 7;
  - l'eliminazione passa da `allegati.eliminaCon(TipoProprietario.spesa, id, () => <eliminazione della Fase 3>)`.
- `AttivitaFormPage` (in modifica) + `required SpeseRepository spese`: sezione "Spese collegate" con un `CollegamentoSpesaAttivita` per spesa ("{titolo} · {importo}", con `formattaImporto` e "~" se stimato), che apre `SpesaFormPage`; sotto, "Aggiungi spesa collegata" → `SpesaFormPage(attivitaIniziale: attivita)`. Al ritorno la sezione si ricarica.

- [ ] **Passo 1: test:**
  - `scegliAttivita`: "Nessuna" → `(attivita: null)`; tocco su "Riparare il rubinetto" → quell'attività;
  - `ModificaSpesaPage` con `attivitaIniziale` → si vede il collegamento e il salvataggio manda il suo id; "Collega a un'attività" → scelta → salvataggio con l'id scelto;
  - `ModificaSpesaPage` mostra "Aggiungi allegato"; l'eliminazione chiama `eliminaCon` con `TipoProprietario.spesa`;
  - `AttivitaFormPage` mostra "Idraulico · 120,00 €"; tocco → si apre il modulo della spesa;
  - i test esistenti della Fase 3 restano verdi.
- [ ] **Passo 2:** FAIL.
- [ ] **Passo 3:** implementare.
- [ ] **Passo 4:** `flutter test` e `flutter analyze` → verdi.
- [ ] **Passo 5: commit** `feat: collegamento spesa ↔ attività e allegati delle spese` e push.

---

### Task 10: Storico con ricerca e filtri

**File:**
- Crea: `lib/storico/voce_storico.dart`, `lib/storico/storico_controller.dart`, `lib/storico/storico_page.dart`
- Modifica: lo scheletro; `formattaMeseAnno` in `lib/ui/formati.dart` è già implementata e testata
- Test: `test/storico/filtra_storico_test.dart`, `test/storico/storico_controller_test.dart`, `test/storico/storico_page_test.dart`

**Interfacce:**
- ```dart
  sealed class VoceStorico { DateTime get quando; String get titolo; String get testoCercabile; }
  final class VoceSpesa extends VoceStorico { VoceSpesa(this.spesa); final Spesa spesa; }          // pagataIl; titolo + note
  final class VoceAttivita extends VoceStorico { VoceAttivita(this.attivita); final Attivita attivita; } // fattaIl; titolo + descrizione
  enum TipoVoce { spesa('Spese'), attivita('Attività') }
  enum PeriodoStorico { tutto('Tutto'), questoMese('Questo mese'), ultimi3Mesi('Ultimi 3 mesi'), questAnno("Quest'anno") }
  class FiltriStorico {
    const FiltriStorico({this.testo = '', this.tipi = const {}, this.categorie = const {}, this.periodo = PeriodoStorico.tutto});
    FiltriStorico copyWith({...});
  }
  String normalizzaTesto(String testo); // minuscolo, senza accenti, spazi compressi, senza spazi ai bordi
  List<VoceStorico> filtraStorico(List<VoceStorico> voci, FiltriStorico filtri, {required DateTime oggi}); // dalla più recente
  ```
  Regole (decisione 13): `tipi` o `categorie` vuoti = nessun filtro; ogni parola del testo deve comparire in `testoCercabile`; i periodi partono dal giorno 1 del mese corrente, di due mesi prima o di gennaio.
- `String formattaMeseAnno(DateTime data)` → `'Novembre 2026'`.
- `StoricoController({required SpeseRepository spese, required AttivitaRepository attivita, DateTime Function()? oggi})`: `List<VoceStorico> get risultati`, `FiltriStorico get filtri`, `bool get vuoto` (nessuna voce prima dei filtri), `bool get caricamento`, `String? get errore`, `Future<void> carica()` (spese pagate e attività fatte insieme, con `Future.wait`), `void cambiaFiltri(FiltriStorico filtri)`.
- `StoricoPage({super.key, required StoricoController controller, required void Function(VoceStorico voce) onApri, Map<String, String> nomiMembri = const {}})`:
  - titolo "Storico", `SearchBar` (chiave `storico-cerca`, suggerimento "Cerca nello storico", icona `search_rounded`);
  - una fila che scorre in orizzontale con i `FilterChip` "Spese", "Attività" e le 8 categorie (con la loro icona); una seconda fila con i 4 periodi (se ne sceglie uno);
  - le voci raggruppate per mese con `IntestazioneSezione(formattaMeseAnno(...))`: le spese con `RigaSpesa` pagata ("Pagata il 3 nov da Luca"), le attività con `RigaAttivita` fatta;
  - `vuoto` → `StatoVuoto` con `history_rounded` e i testi della tabella; nessun risultato → `StatoVuoto` con `search_off_rounded`, "Nessun risultato" e "Togli i filtri" (filtri azzerati, anche il testo della ricerca);
  - tocco su una voce → `onApri`. Lo scheletro apre `AttivitaFormPage` o `ModificaSpesaPage` e al ritorno chiama `carica()`; anche aprire la scheda Storico chiama `carica()`.

- [ ] **Passo 1: test.**
  - `filtraStorico` (con `oggi = DateTime(2026, 11, 28)`):
    - ordine dalla più recente;
    - `'  RUBINETTO '` trova "Riparare il rubinetto"; `'attivita'` trova "Manutenzione attività"; `'idraulico fattura'` trova solo la voce con tutte e due le parole (Possibili problemi 5);
    - tipo Attività → solo attività; categoria Luce → solo spese della luce, nessuna attività; categoria Luce + tipo Attività → lista vuota;
    - Questo mese: include `DateTime(2026, 11, 1)`, esclude `DateTime(2026, 10, 31, 23, 59)`; Ultimi 3 mesi: include `DateTime(2026, 9, 1)`; Quest'anno: esclude `DateTime(2025, 12, 31)`.
  - `normalizzaTesto('  Attività   Fatta ') == 'attivita fatta'`; `formattaMeseAnno` è già coperta da `test/ui/formati_test.dart`.
  - Controller: `carica` unisce spese pagate e attività fatte; errore di una delle due → `errore`.
  - Pagina:
    - scrivere "rubinetto" lascia solo quella riga; il chip "Attività" nasconde le spese;
    - Luce + Attività → "Nessun risultato", "Togli i filtri" → tornano tutte le righe (Possibili problemi 5);
    - si vedono "Pagata il 3 nov da Luca", "Fatta il 5 nov da Luca" e "Novembre 2026";
    - tocco su una riga → `onApri` con quella voce;
    - testo a 1,5× senza overflow (i chip scorrono).
- [ ] **Passo 2:** FAIL.
- [ ] **Passo 3:** implementare.
- [ ] **Passo 4:** `flutter test` e `flutter analyze` → verdi.
- [ ] **Passo 5: commit** `feat: Storico con ricerca e filtri` e push.

---

### Task 11: Prova completa e chiusura

**File:** nessuno nuovo (solo correzioni se la prova trova problemi, ognuna con il suo test).

- [ ] **Passo 1:** `flutter test` e `flutter analyze` → verdi; `get_advisors(security)` e `get_advisors(performance)` → nessun errore nuovo.
- [ ] **Passo 2: prova in Chrome** con il browser integrato (configurazione `app` di `.claude/launch.json`, oppure `flutter run -d web-server --web-port 8080 --dart-define-from-file=env/dev.json` in background). 👤 Se serve accedere, la password la scrive solo lo sviluppatore. Percorso:
  1. `+` → "Attività" → "Riparare il rubinetto", scadenza tra 3 giorni → "Salva" → compare nella scheda Attività e nel "Da fare" della Dashboard;
  2. aprirla → "Aggiungi spesa collegata" → "Idraulico", 120 € → salvata; nell'attività compare "Idraulico · 120,00 €";
  3. casella nella Dashboard → "Attività fatta" → "Annulla" → torna; di nuovo la casella → sparisce;
  4. Storico: c'è l'attività fatta; "rubinetto" la trova; Luce + Attività → "Nessun risultato"; tocco → dettaglio con la spesa collegata;
  5. con `execute_sql`: le righe di `tasks` e la spesa con `attivita_id` ci sono.
- [ ] **Passo 3: allegati sull'emulatore Android `Pixel_9`** (adb in `%LOCALAPPDATA%\Android\sdk\platform-tools\adb.exe`; `KEYCODE_WAKEUP` se lo schermo è nero; screenshot con Bash). Una foto e un PDF di prova creati nello **scratchpad** e copiati con `adb push` in `/sdcard/Download/`. `flutter run -d <emulatore> --dart-define-from-file=env/dev.json` (esecuzione di sviluppo, non una build da distribuire). Poi:
  1. allegato con "Scatta una foto" (fotocamera virtuale) → nessuna richiesta di permesso in più, la miniatura compare;
  2. "Scegli dalla galleria" e "Scegli un PDF" → compaiono; "Apri" sul PDF lo apre nel visore o nel browser;
  3. "Elimina" su un allegato → sparisce; con `execute_sql` le righe di `attachments` e gli oggetti del bucket `allegati` sono lo stesso numero;
  4. eliminare l'attività → con `execute_sql` spariscono le sue righe e i suoi file.
- [ ] **Passo 4:** versione in `pubspec.yaml` secondo la regola usata dalla Fase 3 (Task 0); niente APK, `.ipa` né release. Commit `chore: versione 0.4.0` (se la regola lo prevede) e push.
- [ ] **Passo 5:** CI su `main` verde (`gh run watch`); cartella `.superpowers/sdd/<piano>/` rimossa se c'è.

---

### Revisione finale

- [ ] Un subagente revisore su modello **opus** controlla tutto il lavoro della fase (`git diff <commit prima del Task 1>..HEAD`) contro le due spec e questo piano.
- [ ] I problemi **Critical** e **Important** si correggono in TDD (prima il test che li mostra), con commit e push; poi test, analyze e CI di nuovo verdi.
- [ ] Messaggio finale alla sessione che ha avviato la Fase 4, con **"Rulings I made"** (le decisioni sopra, più quelle prese durante il lavoro) e **"Deferred minors"** (i rischi accettati e i punti minori della revisione).

---

**Fine della Fase 4:** in casa si tengono le cose da fare, si allegano ricevute e fatture (foto e PDF) a spese e attività, si collega una spesa all'attività da cui nasce e si ritrova tutto nello Storico. La prossima è la **Fase 5 "Spese ricorrenti"** (quando copia una spesa, **non** deve copiare allegati né `attivita_id`: spec §7.4).

## Registro dell'allineamento

*(Lo compila il Task 0: ogni nome o interfaccia cambiati rispetto alle ipotesi, e i passi tolti perché già fatti dalla Fase 3.)*

- **Task 0:** il progetto ha `ModificaSpesaPage` (con `SpeseController`) e non `SpesaFormPage`; `formattaMeseAnno` e il relativo test esistono già; `expenses` non ha ancora una chiave composta `(id, home_id)`, quindi la Fase 4 deve aggiungere il vincolo prima delle chiavi esterne composte. Le date `date` sono serializzate come `yyyy-MM-dd` dall'helper `_data`.

## Registro dell'esecuzione

*(Codex ha fatto il Task 0, il Task 3 e le bozze dei Task 1, 2, 4–8; il resto e il completamento delle bozze sono di Claude.)*

- **Task 1–2:** le migrazioni di Codex aggiungono permessi **per colonna** (come la Fase 3 per `expenses`): `fatta_da` non si scrive dall'app, `home_id` non cambia. Test SQL scritti e verdi; le chiavi esterne composte hanno indici composti (anche `expenses (attivita_id, home_id)`, sistemato nella migrazione degli allegati).
- **Task 4–5:** fake spostati in `test/fakes.dart`; le miniature che non arrivano non bloccano il salvataggio; un aggiornamento fallito non svuota più la lista delle attività.
- **Task 6:** `SceglitoreFileReale` usa `FilePicker.pickFile` + `readAsBytes()` (file_picker 13 non ha più `withData`); errori della fotocamera (PlatformException) gestiti.
- **Task 7:** pagina riscritta: in più `spese` e `apriSpesa` (Task 9) e `apriUrl` per i test.
- **Task 8:** `AttivitaPage({controller, onApri, onAggiungi})` al posto di `onApri(Attivita?)`; la Dashboard ascolta spese **e** attività; `CasaApp` riceve `attivita` e `allegati: (homeId) => …` (il repository degli allegati nasce quando si conosce la casa).
- **Task 9:** `ModificaSpesaPage` ha `attivitaIniziale`, `attivita`, `allegati`, `sceglitore`, `apriAttivita`; `BozzaSpesa.toJson` scrive sempre `attivita_id` (null toglie il collegamento). Le due pagine si aprono a vicenda tramite callback di `SchermataPrincipale`.
- **Task 10:** in più la correzione del `chipTheme` (avviso della Fase 3): l'etichetta dei `FilterChip` era un `WidgetStateTextStyle` letto come stile senza colore.
