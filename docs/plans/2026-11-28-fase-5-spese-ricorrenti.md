# Fase 5 – Spese ricorrenti: piano di lavoro

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Obiettivo:** una spesa può **ripetersi** (ogni mese, ogni 2 mesi, ogni 3 mesi, ogni anno). Quando la si segna come pagata nasce da sola la spesa successiva, con la nuova scadenza; per le spese a importo variabile l'importo è **stimato** ("~84,00 €") finché l'utente non scrive quello vero. Annullando il "pagata" la copia ancora da pagare sparisce. Nel modulo c'è il menu "Si ripete"; nelle liste le spese ricorrenti hanno l'icona ↻ e la frequenza.

**Architettura:**
- **Database:** due colonne nuove su `expenses`: `ricorrenza` (testo con `check`) e `generata_da` (la spesa da cui è nata). La spesa successiva **la crea il database** dentro `private.segna_pagata_impl`, nella stessa transazione del pagamento: così è atomico, vale per tutti e due i telefoni e un doppio tocco o due persone che pagano insieme non creano doppioni (`unique (generata_da)`). `private.annulla_pagata_impl` cancella la copia se è ancora da pagare. La nuova scadenza si calcola **solo in SQL** (`date + interval`, che usa già l'ultimo giorno del mese quando il giorno non esiste).
- **App:** `Ricorrenza` è un enum come `CategoriaSpesa`. `Spesa` e `BozzaSpesa` ricevono i campi nuovi; il repository impara a leggere la copia (`successivaDi`); lo `SpeseController` la aggiunge alla lista dopo il pagamento e la toglie dopo l'annullamento. Nessun calcolo di date in Dart: la data della copia arriva dal database.

**Tecnologie:** Flutter 3.47.5, `supabase_flutter` 2.18.3, il kit UI (`lib/ui/kit.dart`), Supabase Postgres 17, MCP Supabase (`execute_sql`, `apply_migration`, `get_advisors`).

**Spec:**
- [docs/specs/2026-11-27-assistente-casa-design.md](../specs/2026-11-27-assistente-casa-design.md): §7.3 (Spesa: `ricorrenza`, `importo_variabile`, `importo_stimato`, `generata_da`), §7.4 ("Spese ricorrenti", "Da pagare questo mese"), §7.6 (fase 5).
- [docs/specs/2026-11-27-kit-ui-design.md](../specs/2026-11-27-kit-ui-design.md): §8.3 (`RigaSpesa`), §8.7 (ricorrenza = `DropdownMenu` vestito dal tema, importo variabile = `Switch`, `DialogoConferma`), §9.

**Modo di lavorare:** come per le Fasi 3 e 4, lo sviluppatore ha deciso di **andare avanti senza fermarsi**: niente conferme intermedie, le spiegazioni arrivano tutte insieme alla fine; si scrive solo se serve davvero. Esecuzione con superpowers:executing-plans in modalità **Native** + superpowers:test-driven-development, direttamente su `main`, **push dopo ogni task**. 👤 indica i passi dello sviluppatore. Per l'SQL si caricano prima le skill `supabase` e `supabase-postgres-best-practices`.

**Le Fasi 3 e 4 sono in corso mentre si scrive questo piano:** i nomi presi dal loro codice sono letti dal codice della Fase 3 già su `main` (modello `Spesa`, `SpeseRepository`, `SpeseController`, migrazione `20261128120000_expenses.sql`) e dal piano della Fase 4 (allegati, `attivita_id`, Storico). Il **Task 0** li ricontrolla sul codice finito e corregge il piano prima di cominciare.

## Decisioni di chi costruisce (da riportare nel messaggio finale)

1. **La copia nasce nel database**, dentro la RPC `segna_pagata` già esistente (stessa firma, stesso tipo restituito): niente RPC nuova da chiamare dopo, niente finestra in cui la spesa è pagata ma la successiva non esiste.
2. **Una sola copia per spesa:** `generata_da` è `unique`. L'inserimento usa `on conflict (generata_da) do nothing`: se la copia esiste già (per esempio pagata dall'altra persona dopo un annullamento), non se ne crea un'altra.
3. **La copia si crea solo nel momento del pagamento.** Mettere la ricorrenza su una spesa già pagata non crea niente; la catena continua dalla spesa **aperta** (la copia più recente). La ricorrenza resta anche sulla spesa pagata: è la storia di com'era.
4. **Cosa si copia** (spec §7.4): `titolo`, `categoria`, `ricorrenza`, `importo_variabile`, `importo`; `importo_stimato = importo_variabile`; `generata_da = id` della pagata; `home_id` uguale; `creata_da` = chi ha pagato. **Non** si copiano `note`, allegati, `pagata_il`/`pagata_da` e `attivita_id`.
5. **Nuova scadenza = vecchia scadenza + intervallo** alla lettera, con `(scadenza + interval 'n months')::date`: il 31 gennaio diventa il 28 (o 29) febbraio. Effetto accettato: dopo un mese corto il giorno resta quello (31/1 → 28/2 → 28/3). Serve una colonna "giorno di riferimento" per evitarlo: è tra i "Deferred minors".
6. **Pagare in ritardo:** la copia parte dalla **scadenza**, non dal giorno del pagamento. L'affitto dell'1 ottobre pagato il 15 novembre crea quello dell'1 novembre, già scaduto: è giusto, quel mese va pagato.
7. **Annullare il "pagata"** (spec §7.4): la RPC `annulla_pagata` cancella **nella stessa transazione** la copia se è ancora da pagare; se è già pagata resta com'è. La conferma è il dialogo che la Fase 3 mostra già: per una spesa con la copia aperta la frase dice anche che quella copia sparisce.
8. **Allegati della copia cancellata:** l'annullamento passa da `allegati.eliminaCon` della Fase 4 (legge i percorsi dei file della copia, chiama la RPC, poi toglie i file). Così non restano file orfani.
9. **Importo stimato giusto:** se l'importo stimato è già quello vero, l'utente non deve riscriverlo uguale. Nel modulo, sotto l'importo di una spesa stimata, c'è la frase "Importo stimato dalla spesa precedente" con il pulsante **"È giusto"**, che al salvataggio toglie la "~".
10. **Nomi in italiano per l'utente:** il menu si chiama **"Si ripete"**, con "Mai", "Ogni mese", "Ogni 2 mesi", "Ogni 3 mesi", "Ogni anno". Nel database i valori restano quelli della spec (`nessuna`, `mensile`, `bimestrale`, `trimestrale`, `annuale`).
11. **Nelle liste** la frequenza si vede solo sulle spese **da pagare** (icona `repeat_rounded` + "Ogni mese"): sulle pagate dello Storico non serve.
12. **Dopo il pagamento** il messaggio diventa "Spesa pagata · la prossima scade il {data breve}" (con "Annulla"), così l'utente vede subito che la copia è nata.

## Vincoli globali

- **Sicurezza** (come le Fasi 2–4):
  - RLS già attiva su `expenses`; le policy non cambiano;
  - permessi **per colonna**: `ricorrenza` si scrive con `insert` e `update`; `generata_da` **mai** dall'app (solo dalla RPC);
  - le funzioni `security definer` restano in `private` con `set search_path = ''`, controllano `auth.uid()` e la casa con `(select private.my_home_id())`;
  - un indice per ogni chiave esterna (`generata_da` ha già quello del vincolo `unique`);
  - `get_advisors(security)` senza errori nuovi, `get_advisors(performance)` valutato.
- **Migrazioni:** file in `supabase/migrations/` con un timestamp **dopo l'ultimo della Fase 4**; test in `supabase/tests/` dentro `begin … rollback`. Si itera con `execute_sql` (migrazione + test in una transazione annullata) e si usa `apply_migration` **solo** con il test verde. Le funzioni si cambiano con `create or replace` (stessa firma e stesso tipo restituito, così i `grant` restano).
- **Kit UI:** si importa `lib/ui/kit.dart`. Niente `Color(0x…)` fuori da `lib/ui/colori.dart` e `lib/ui/categorie.dart` (c'è un test); colori da `CasaColori.of(context)`, misure da `lib/ui/tokens.dart` (`Spazi`, `Raggi`, `Misure`), formati da `lib/ui/formati.dart` (`formattaImporto`, `formattaDataBreve`, …). Il `DropdownMenu` usa il `dropdownMenuTheme` già in `lib/ui/tema.dart`, con `expandedInsets: EdgeInsets.zero` come nel catalogo.
- **Testo fino a 1,5×** senza overflow: ogni schermata o pezzo toccato ha un test con `scala: 1.5`. Aree da toccare ≥ 48×48. L'icona ↻ ha sempre accanto la frequenza scritta (il simbolo da solo non basta).
- **Dati:** in `order()` sempre `ascending:` esplicito; le date senza ora viaggiano come `'yyyy-MM-dd'`. Nessun dato personale nella repo.
- **Git:** repo pubblica. Prima di ogni push `git log -1 --format=%ae` deve dare l'email noreply (non stampare altre email). I commit finiscono con `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Si committano solo i file di questa fase.
- **Fuori da questa fase:** ricorrenza delle attività (spec §7.3: niente), notifiche (Fase 8), aggiornamenti in tempo reale tra i due telefoni (Fase 7).
- **Testi dell'interfaccia:**

  | Situazione | Testo |
  |---|---|
  | etichetta del menu | "Si ripete" |
  | voci del menu | "Mai", "Ogni mese", "Ogni 2 mesi", "Ogni 3 mesi", "Ogni anno" |
  | frase sotto il menu (se non è "Mai") | "Quando la segni come pagata, si crea da sola la prossima." |
  | spesa stimata, sotto l'importo | "Importo stimato dalla spesa precedente" + pulsante "È giusto" |
  | dopo "È giusto" | "Importo confermato" (la frase sostituisce quella sopra fino al salvataggio) |
  | pagata, con la copia | "Spesa pagata · la prossima scade il {formattaDataBreve}" + "Annulla" |
  | dialogo di annullamento, con la copia aperta | "Annullare il pagamento?" / "La spesa torna tra quelle da pagare e quella del {formattaDataBreve} viene cancellata." / "Annulla pagamento" |
  | riga di una spesa ricorrente | "{data breve} · ↻ Ogni mese" (con "stimato" se serve: "{data breve} · stimato · ↻ Ogni mese") |

## Possibili problemi da controllare

1. **Fine mese e fine anno:** 31/1 → 28/2 (29/2 negli anni bisestili), 30/12 ogni 2 mesi → 28/2, 30/11 ogni 3 mesi → 28/2, 29/2/2028 ogni anno → 28/2/2029, 15/12 ogni mese → 15/1 dell'anno dopo. Test SQL (Task 1).
2. **Doppio pagamento:** due chiamate a `segna_pagata` (doppio tocco, o le due persone insieme) → una sola copia. Pagare, annullare quando la copia è già pagata e ripagare → nessun doppione. Test SQL (Task 1) e del controller (Task 3).
3. **Annullare per sbaglio:** con la copia ancora da pagare, "Annulla" → dialogo che dice cosa sparisce → la copia esce da database e lista; con la copia già pagata resta. Test SQL (Task 1), controller (Task 3), modulo (Task 4).
4. **Importo stimato:** la copia della luce mostra "~84,00 €" in lista, in Dashboard e nel totale del mese ("~"); scrivendo l'importo vero o premendo "È giusto" la "~" sparisce; cambiando solo il titolo resta. Test (Task 3, 4, 5).
5. **Fermare la ricorrenza:** si mette "Mai" sulla spesa aperta e la si paga → nessuna copia. Cambiare l'importo della spesa aperta (l'affitto aumenta) → la copia successiva ha l'importo nuovo. Test SQL (Task 1) e modulo (Task 4).

---

### Task 0: Allineamento con il codice delle Fasi 3 e 4

**File:**
- Modifica: questo piano.

- [ ] **Passo 1: punto di partenza** (solo dopo il via della sessione che ha avviato la Fase 5)
  - `git pull --ff-only`, poi `git status --porcelain` → vuoto (se ci sono modifiche non nostre, fermarsi e chiedere con `SendMessage`);
  - `flutter test` e `flutter analyze` → tutto verde;
  - `"/c/Program Files/GitHub CLI/gh.exe" run list --branch main -L 1` → l'ultima CI è verde.
- [ ] **Passo 2: leggere le Fasi 3 e 4:** i loro piani (con il "Registro dell'allineamento" della Fase 4), le migrazioni dopo `20261128120000`, `lib/spese/`, il modulo della spesa, `lib/allegati/`, lo Storico, `lib/ui/liste/riga_spesa.dart` e `test/fakes.dart`. Compilare la tabella:

  | Nome usato in questo piano | Nome vero |
  |---|---|
  | `public.expenses` con `importo_variabile`, `importo_stimato`, `pagata_il`, `pagata_da`, `note`, `attivita_id` | |
  | grant per colonna di `insert` e `update` su `expenses` (elenco attuale delle colonne) | |
  | `private.segna_pagata_impl(uuid)` / `private.annulla_pagata_impl(uuid)` (corpo attuale, compreso quello che vi ha aggiunto la Fase 4) | |
  | `Spesa` / `BozzaSpesa` in `lib/spese/spesa.dart` (campi, `fromJson`, `toJson`, `BozzaSpesa.da`) | |
  | `SpeseRepository` / `SupabaseSpeseRepository` (`daPagare`, `segnaPagata`, `annullaPagata`, `pagate`, `collegateA`) | |
  | `SpeseController` (`segnaPagata`, `annullaPagata`, `modifica`) e chi lo usa (Dashboard, Spese, Storico, modulo dell'attività) | |
  | `ModificaSpesaPage` (`lib/spese/modifica_spesa_page.dart`): `_segnaPagata`, dialogo "Annullare il pagamento?", `SwitchListTile` "Importo variabile", SnackBar | |
  | annullamento del pagamento nello Storico (Fase 4: c'è? con quale dialogo?) | |
  | `AllegatiRepository.eliminaCon(TipoProprietario, String, Future<void> Function())` e come arriva al modulo della spesa | |
  | `RigaSpesa` (parametri attuali) e tutti i punti che la creano | |
  | `FakeSpeseRepository` (contatori, `spese`, `_da`) | |
  | timestamp dell'ultima migrazione; versione in `pubspec.yaml` e regola delle versioni | |

- [ ] **Passo 3: correggere il piano.** Sostituire ovunque i nomi ipotizzati con quelli veri; aggiornare i blocchi **Interfacce**, il timestamp della migrazione (dopo l'ultimo della Fase 4), le colonne dei `grant` (vanno ripetute **tutte**, comprese quelle aggiunte dalla Fase 4) e il corpo delle due funzioni `private.*_impl` (la versione nuova deve tenere quello che la Fase 4 vi ha messo). Se la Fase 4 non ha `eliminaCon` o se lo Storico annulla il pagamento in un altro modo, adattare la decisione 8 e il Task 4. Annotare ogni cambiamento nel **Registro dell'allineamento** in fondo.
- [ ] **Passo 4: commit** `docs: piano della Fase 5 allineato al codice delle Fasi 3 e 4` e push.

---

### Task 1: Ricorrenza nel database e copia al pagamento (TDD con test SQL)

**File:**
- Test: `supabase/tests/ricorrenza_test.sql`
- Crea: `supabase/migrations/20261128140000_ricorrenza.sql` (timestamp dal Task 0)

**Interfacce:**
- `public.expenses`, colonne nuove:
  - `ricorrenza text not null default 'nessuna' check (ricorrenza in ('nessuna', 'mensile', 'bimestrale', 'trimestrale', 'annuale'))`
  - `generata_da uuid references public.expenses (id) on delete set null`, con `constraint expenses_generata_da_unica unique (generata_da)` (fa anche da indice della chiave esterna; più `null` sono ammessi).
- `private.prossima_scadenza(p_scadenza date, p_ricorrenza text) returns date`: `language sql immutable`, `set search_path = ''`; `nessuna` → `null`; altrimenti `(p_scadenza + make_interval(months => n))::date` con n = 1, 2, 3, 12. `revoke all … from public, anon, authenticated`: la chiama solo la `_impl`, che è `security definer` e gira come proprietario.
- `create or replace private.segna_pagata_impl(p_id uuid) returns public.expenses`: come prima; in più, **solo nel ramo in cui l'`update` ha appena segnato la spesa** e `ricorrenza <> 'nessuna'`:
  ```sql
  insert into public.expenses (home_id, titolo, importo, categoria, scadenza, ricorrenza,
                               importo_variabile, importo_stimato, generata_da)
  values (v_spesa.home_id, v_spesa.titolo, v_spesa.importo, v_spesa.categoria,
          private.prossima_scadenza(v_spesa.scadenza, v_spesa.ricorrenza), v_spesa.ricorrenza,
          v_spesa.importo_variabile, v_spesa.importo_variabile, v_spesa.id)
  on conflict (generata_da) do nothing;
  ```
  (`creata_da` prende il default `auth.uid()`). Restituisce sempre la spesa pagata.
- `create or replace private.annulla_pagata_impl(p_id uuid) returns public.expenses`: come prima; dopo l'`update` riuscito, `delete from public.expenses where generata_da = p_id and pagata_il is null`.
- Grant per colonna (rifatti per intero, con i nomi veri dal Task 0): `insert (…, ricorrenza)` e `update (…, ricorrenza)`. `generata_da` resta fuori da entrambi.

- [ ] **Passo 1: scrivere il test** con la stessa struttura di `expenses_test.sql` (A e B nella stessa casa, C in un'altra; blocchi `do $$ … raise exception 'FAIL n: …'`; alla fine `select 'OK'`). Casi:
  1. A inserisce una spesa senza `ricorrenza` → `'nessuna'`; con `'settimanale'` → `check_violation`.
  2. A inserisce con `generata_da` scritto a mano, oppure fa `update … set generata_da` → `insufficient_privilege`.
  3. A crea "Affitto", 850, `affitto`, scadenza 31/1/2027, `mensile`, con note "portone" (e, se la Fase 4 l'ha, `attivita_id` di un'attività di A); B chiama `segna_pagata` → esiste **una** spesa con `generata_da` = affitto: scadenza 28/2/2027, stessi titolo, importo, categoria, `ricorrenza`, `importo_variabile false`, `importo_stimato false`, `note` null, `attivita_id` null, `pagata_il` null, `creata_da` = B, `home_id` della casa di A.
  4. Seconda `segna_pagata` sulla stessa spesa → ancora una sola copia.
  5. Date (Possibili problemi 1), una spesa per caso pagata da A, controllando la scadenza della copia: 30/12/2026 `bimestrale` → 28/2/2027; 30/11/2026 `trimestrale` → 28/2/2027; 29/2/2028 `annuale` → 28/2/2029; 15/12/2026 `mensile` → 15/1/2027; 31/1/2028 `mensile` → 29/2/2028.
  6. "Luce" 84, `importo_variabile true`, `mensile`, `importo_stimato false` → la copia ha `importo_stimato true` e importo 84.
  7. Una spesa `nessuna` pagata → nessuna riga con `generata_da` = il suo id.
  8. Si cambia l'importo della copia aperta dell'affitto a 900 e la si paga → la copia nuova ha 900 (Possibili problemi 5); si mette `ricorrenza = 'nessuna'` sull'ultima copia e la si paga → nessuna copia nuova.
  9. `annulla_pagata` di una spesa con la copia ancora da pagare → la copia non c'è più, la spesa è da pagare (Possibili problemi 3).
  10. Si paga di nuovo, B paga anche la copia, A annulla il pagamento dell'originale → la copia pagata resta; A ripaga l'originale → sempre una sola riga con quel `generata_da` (Possibili problemi 2).
  11. C chiama `segna_pagata` su una spesa ricorrente di A → `SPESA_NON_TROVATA` e nessuna copia creata.
  12. A elimina una spesa pagata che ha una copia → la copia resta con `generata_da` null.
- [ ] **Passo 2:** `execute_sql` con il test → fallisce (`column "ricorrenza" … does not exist`).
- [ ] **Passo 3:** scrivere la migrazione.
- [ ] **Passo 4:** `execute_sql` con `begin; <migrazione>; <test senza begin/rollback>; rollback;` → `OK`. Anche `supabase/tests/expenses_test.sql` (e i test della Fase 4 che toccano le spese) devono dare ancora `OK` dopo la migrazione.
- [ ] **Passo 5:** `apply_migration` con nome `ricorrenza`, poi i test → `OK`.
- [ ] **Passo 6:** `get_advisors(security)` → nessun errore nuovo; `get_advisors(performance)` → nessun indice mancante su `generata_da`.
- [ ] **Passo 7: commit** `feat(db): spese ricorrenti, la successiva nasce al pagamento` e push.

---

### Task 2: `Ricorrenza` nel modello e nel repository

**File:**
- Crea: `lib/core/ricorrenza.dart`
- Modifica: `lib/spese/spesa.dart`, `lib/spese/spese_repository.dart`, `test/fakes.dart`
- Test: `test/core/ricorrenza_test.dart`, `test/spese/spesa_test.dart`

**Interfacce:**
- ```dart
  /// Ogni quanto si ripete una spesa (spec §7.3). Il nome è il valore nel database.
  enum Ricorrenza {
    nessuna('Mai'),
    mensile('Ogni mese'),
    bimestrale('Ogni 2 mesi'),
    trimestrale('Ogni 3 mesi'),
    annuale('Ogni anno');
    const Ricorrenza(this.etichetta);
    final String etichetta;
    bool get ripete;               // this != nessuna
  }
  ```
  Esportato da dove si esporta `CategoriaSpesa` (Task 0).
- `Spesa` + `final Ricorrenza ricorrenza` (default `Ricorrenza.nessuna`) e `final String? generataDa`; `fromJson` legge `ricorrenza` (assente o null → `nessuna`) e `generata_da`.
- `BozzaSpesa` + `final Ricorrenza ricorrenza` (default `nessuna`); `BozzaSpesa.da` la copia; `toJson` aggiunge `'ricorrenza': ricorrenza.name`. Mai `generata_da`.
- `SpeseRepository` + `Future<Spesa?> successivaDi(String id);` → Supabase: `.from('expenses').select().eq('generata_da', id).maybeSingle()` dentro `traduciErrori`.
- `FakeSpeseRepository`:
  - `segnaPagata` di una spesa con `ricorrenza.ripete` aggiunge a `spese` una copia (`generataDa` = id, scadenza = `DateTime(s.year, s.month + mesi, s.day)` **con il giorno limitato all'ultimo del mese**, `importoStimato = importoVariabile`) solo se non c'è già una spesa con quel `generataDa`: imita il database;
  - `annullaPagata` toglie da `spese` la copia non pagata;
  - `successivaDi` + contatore `successivaDiChiamate`.

- [ ] **Passo 1: test.**
  - `Ricorrenza.values.map((r) => r.etichetta)` → `['Mai', 'Ogni mese', 'Ogni 2 mesi', 'Ogni 3 mesi', 'Ogni anno']`; `Ricorrenza.nessuna.ripete == false`, `Ricorrenza.annuale.ripete == true`.
  - `Spesa.fromJson({..., 'ricorrenza': 'bimestrale', 'generata_da': 'x'})` → `Ricorrenza.bimestrale`, `generataDa == 'x'`; una riga senza le due chiavi → `nessuna`, `null`.
  - `BozzaSpesa(..., ricorrenza: Ricorrenza.mensile).toJson()` contiene `'ricorrenza': 'mensile'` e non contiene `generata_da`; `BozzaSpesa.da(spesa)` tiene la ricorrenza.
- [ ] **Passo 2:** `flutter test test/core test/spese` → FAIL.
- [ ] **Passo 3:** implementare (anche `SupabaseSpeseRepository.successivaDi` e il fake; il repository Supabase si prova nel Task 6).
- [ ] **Passo 4:** `flutter test` e `flutter analyze` → verdi.
- [ ] **Passo 5: commit** `feat: ricorrenza nel modello della spesa e lettura della successiva` e push.

---

### Task 3: `SpeseController`: la copia entra ed esce dalla lista

**File:**
- Modifica: `lib/spese/spese_controller.dart`
- Test: `test/spese/spese_controller_test.dart`

**Interfacce:**
- `segnaPagata(Spesa spesa)` (firma invariata): dopo la RPC, se `spesa.ricorrenza.ripete`, chiama `repository.successivaDi(spesa.id)` e, se non è null e non è pagata, la mette nella lista (in ordine). Se `successivaDi` fallisce, il pagamento resta valido: si chiama `carica()` per rimettere la lista in pari, senza lanciare.
- `Spesa? copiaDi(Spesa spesa)`: la spesa **da pagare** della lista con `generataDa == spesa.id`, oppure null. Serve al messaggio dopo il pagamento e al dialogo di annullamento.
- `annullaPagata(Spesa spesa)` (firma invariata): dopo la RPC toglie dalla lista la spesa non pagata con `generataDa == spesa.id`.
- `modifica(Spesa spesa, BozzaSpesa bozza, {bool importoConfermato = false})`: `importoStimato = spesa.importoStimato && !importoConfermato && bozza.importo == spesa.importo` (decisione 9).

- [ ] **Passo 1: test:**
  - `segnaPagata di una mensile → la pagata esce, la copia entra con scadenza un mese dopo, copiaDi la trova`;
  - `segnaPagata di una nessuna → successivaDi del repository non chiamato`;
  - `segnaPagata due volte di fila (doppio tocco) → una sola copia nella lista` (Possibili problemi 2);
  - `successivaDi del repository che lancia → nessuna eccezione, carica richiamato`;
  - `annullaPagata → la pagata rientra, la copia non pagata esce`;
  - `modifica di una stimata con importoConfermato: true e stesso importo → ultimoStimato false`; senza → `true` (Possibili problemi 4).
- [ ] **Passo 2:** FAIL.
- [ ] **Passo 3:** implementare.
- [ ] **Passo 4:** `flutter test` e `flutter analyze` → verdi.
- [ ] **Passo 5: commit** `feat: la spesa successiva compare e sparisce con pagamento e annullamento` e push.

---

### Task 4: "Si ripete" nel modulo, importo stimato e messaggi

**File:**
- Modifica: `lib/spese/modifica_spesa_page.dart` (nome vero dal Task 0), e il punto dello Storico che annulla il pagamento se la Fase 4 l'ha fatto
- Crea: `lib/spese/annulla_pagamento.dart`
- Test: `test/spese/modifica_spesa_page_test.dart`, `test/spese/annulla_pagamento_test.dart`

**Interfacce:**
- Nel modulo, dopo "Scadenza" e prima dello `Switch` "Importo variabile":
  - `DropdownMenu<Ricorrenza>` con chiave `spesa-ricorrenza`, `label: Text('Si ripete')`, `expandedInsets: EdgeInsets.zero`, una `DropdownMenuEntry` per ogni `Ricorrenza` (`label: r.etichetta`), `initialSelection`: quella della spesa o `nessuna`; il valore entra nella `BozzaSpesa`;
  - se la scelta `ripete`: la frase "Quando la segni come pagata, si crea da sola la prossima." in `bodySmall`, `testoSecondario`.
- Sotto `CampoImporto`, solo se si modifica una spesa con `importoStimato`: riga con "Importo stimato dalla spesa precedente" e `TextButton` "È giusto"; toccato, la riga diventa "Importo confermato" e il salvataggio passa `importoConfermato: true`. Se l'utente cambia l'importo la riga resta com'è (la "~" va via comunque).
- Dopo "Segna come pagata": se `controller.copiaDi(spesa)` non è null, SnackBar "Spesa pagata · la prossima scade il {formattaDataBreve(copia.scadenza)}", altrimenti "Spesa pagata" come prima; azione "Annulla" in tutti e due i casi.
- ```dart
  /// Chiede conferma e annulla il pagamento; se c'è la copia ancora da pagare,
  /// il dialogo dice che sparisce e i suoi allegati vengono tolti (decisione 8).
  /// true se il pagamento è stato annullato.
  Future<bool> annullaPagamento(BuildContext context, {required SpeseController controller,
      required AllegatiRepository allegati, required Spesa pagata});
  ```
  Dialogo con `mostraDialogoConferma`: titolo "Annullare il pagamento?", frase della Fase 3 oppure, con la copia, "La spesa torna tra quelle da pagare e quella del {data breve} viene cancellata.", azione "Annulla pagamento". Con la copia: `allegati.eliminaCon(TipoProprietario.spesa, copia.id, () => controller.annullaPagata(pagata))`; senza: `controller.annullaPagata(pagata)`. La usano la SnackBar del modulo e lo Storico (se annulla il pagamento), al posto del dialogo che c'era.

- [ ] **Passo 1: test:**
  - nuova spesa, "Si ripete" → "Ogni mese" → "Salva" → `ultimaBozza.ricorrenza == Ricorrenza.mensile`, e la frase "Quando la segni come pagata…" era visibile; con "Mai" la frase non c'è;
  - in modifica di una `bimestrale` il menu mostra "Ogni 2 mesi";
  - spesa stimata: si vede "Importo stimato dalla spesa precedente"; "È giusto" → "Importo confermato" → "Salva" → `ultimoStimato == false`; senza toccarlo e cambiando solo il titolo → `true` (Possibili problemi 4);
  - "Segna come pagata" su una mensile con scadenza 1/12 → "Spesa pagata · la prossima scade il 1 gen"; "Annulla" → frase con "quella del 1 gen viene cancellata" → "Annulla pagamento" → `annullaPagataChiamate 1` ed `eliminaCon` chiamato con l'id della copia (Possibili problemi 3);
  - "Annulla" nel dialogo → niente chiamate;
  - su una spesa non ricorrente il messaggio resta "Spesa pagata" e il dialogo quello della Fase 3;
  - con `scala: 1.5` nessun overflow (menu e righe nuove comprese).
- [ ] **Passo 2:** FAIL.
- [ ] **Passo 3:** implementare.
- [ ] **Passo 4:** `flutter test` e `flutter analyze` → verdi.
- [ ] **Passo 5: commit** `feat: "Si ripete" e importo stimato nel modulo della spesa` e push.

---

### Task 5: La ricorrenza nelle liste

**File:**
- Modifica: `lib/ui/liste/riga_spesa.dart`, `lib/ui/catalogo/catalogo_page.dart` (un esempio con la ricorrenza, e il `DropdownMenu` del catalogo con le etichette vere), i punti che creano `RigaSpesa` per le spese da pagare (Spese, Dashboard, collegamenti della Fase 4: elenco dal Task 0)
- Test: `test/ui/liste_test.dart`, `test/spese/spese_page_test.dart`, `test/dashboard/dashboard_page_test.dart`

**Interfacce:**
- `RigaSpesa` + `final String? ricorrenza` (l'etichetta, es. "Ogni mese"; `null` = non si ripete). Per `daPagare` e `scaduta`, se non è null, la riga sotto il titolo è un `Text.rich` (va a capo da sola a 1,5×): il testo di prima + " · " + `WidgetSpan(Icon(Icons.repeat_rounded, size: 14, color: c.testoSecondario))` + " {ricorrenza}". Per `pagata` si ignora (decisione 11). L'icona è decorativa (`excludeFromSemantics` o `ExcludeSemantics`): la frequenza è già scritta.
- Chi crea la riga passa `ricorrenza: spesa.ricorrenza.ripete ? spesa.ricorrenza.etichetta : null`.

- [ ] **Passo 1: test:**
  - `RigaSpesa(ricorrenza: 'Ogni mese', data: 1/12)` → si vede "Ogni mese" e l'icona `repeat_rounded`; scaduta → "Scaduta il 25 nov" e "Ogni mese"; pagata → niente "Ogni mese";
  - senza `ricorrenza` la riga è uguale a prima (i test del kit esistenti restano verdi);
  - Spese: una copia stimata della luce mostra "~84,00 €", "stimato" e "Ogni mese"; Dashboard: il totale del mese ha "~" (Possibili problemi 4);
  - riga con titolo lungo, stimata e ricorrente a `scala: 1.5` in larghezza 320 → nessun overflow.
- [ ] **Passo 2:** FAIL.
- [ ] **Passo 3:** implementare.
- [ ] **Passo 4:** `flutter test` e `flutter analyze` → verdi (anche il test dei colori scritti a mano).
- [ ] **Passo 5: commit** `feat: le spese ricorrenti si riconoscono nelle liste` e push.

---

### Task 6: Prova completa e chiusura

**File:** nessuno nuovo (solo correzioni se la prova trova problemi, ognuna con il suo test).

- [ ] **Passo 1:** `flutter test` e `flutter analyze` → verdi; `get_advisors(security)` e `get_advisors(performance)` → nessun errore nuovo.
- [ ] **Passo 2: prova in Chrome** con il browser integrato (configurazione `app` di `.claude/launch.json`, oppure `flutter run -d web-server --web-port 8080 --dart-define-from-file=env/dev.json` in background). 👤 Se serve accedere, la password la scrive solo lo sviluppatore. Percorso:
  1. `+` → "Spesa" → "Affitto prova", 850 €, scadenza il 31 del mese, "Si ripete: Ogni mese" → in Spese si vede "↻ Ogni mese";
  2. "Segna come pagata" → "Spesa pagata · la prossima scade il …" con l'ultimo giorno del mese dopo; la copia è in Spese;
  3. "Annulla" → il dialogo dice che la copia sparisce → confermare → c'è di nuovo solo l'originale da pagare;
  4. "Luce prova", 84 €, importo variabile, ogni mese → pagata → la copia mostra "~84,00 €" in Spese e "~" nel totale della Dashboard; aprirla → "È giusto" → "Salva" → la "~" sparisce;
  5. mettere "Mai" sulla copia aperta e pagarla → nessuna copia nuova;
  6. con `execute_sql`: le righe di prova hanno `generata_da` giusto e la casa giusta; poi si cancellano le spese di prova (👤 solo se lo sviluppatore vuole).
  7. Testo ingrandito e tema chiaro sul modulo e sulla lista.
- [ ] **Passo 3:** versione in `pubspec.yaml` secondo la regola delle fasi precedenti (Task 0); niente APK, `.ipa` né release. Commit (se la regola lo prevede) e push.
- [ ] **Passo 4:** CI su `main` verde (`gh run watch`); cartella `.superpowers/sdd/<piano>/` rimossa se c'è.

---

### Revisione finale

- [ ] Un subagente revisore su modello **opus** controlla tutto il lavoro della fase (`git diff <commit prima del Task 1>..HEAD`) contro le due spec e questo piano.
- [ ] I problemi **Critical** e **Important** si correggono in TDD (prima il test che li mostra), con commit e push; poi test, analyze e CI di nuovo verdi.
- [ ] Messaggio finale alla sessione che ha avviato la Fase 5, con **"Rulings I made"** (le decisioni sopra, più quelle prese durante il lavoro) e **"Deferred minors"** (almeno: lo slittamento del giorno dopo un mese corto, decisione 5; i punti minori della revisione).

---

**Fine della Fase 5:** affitto, condominio e bollette si ripetono da soli: si paga, e la prossima è già lì, con l'importo stimato quando cambia ogni volta. La prossima è la **Fase 6 "Face ID"**.

## Registro dell'allineamento

*(Lo compila il Task 0: ogni nome o interfaccia cambiati rispetto alle ipotesi, e i passi tolti perché già fatti dalle Fasi 3 e 4.)*
