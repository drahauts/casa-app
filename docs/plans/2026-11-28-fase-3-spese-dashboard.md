# Fase 3 – Spese e Dashboard: piano di lavoro

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Obiettivo:** dopo l'onboarding l'utente arriva nell'app vera:
1. una **Dashboard** con il totale da pagare nel mese, i riquadri delle categorie, le spese in scadenza e (per ora vuoto) "Da fare";
2. una schermata **Spese** con le spese da pagare, per mese o per categoria;
3. **Aggiungi / Modifica spesa**, con "Segna come pagata", l'annullamento del pagamento ed "Elimina";
4. la **barra in basso** (Home · Spese · Attività · Storico) con il **+**;
5. una prima schermata **Impostazioni** (dall'ingranaggio) con nome, casa, codice di invito ed "Esci".

Attività e Storico restano segnaposto "In arrivo" (sono della Fase 4).

**Architettura:**
- **Database:** una tabella `expenses` con RLS per casa e permessi **per colonna**: le colonne del pagamento (`pagata_il`, `pagata_da`) non si scrivono direttamente, ma solo con due RPC (`segna_pagata`, `annulla_pagata`). Come nella Fase 2 sono funzioni `security invoker` in `public` che chiamano funzioni `security definer` nello schema `private`.
- **App:** un `SpeseRepository` (interfaccia + implementazione Supabase) e uno `SpeseController` (`ChangeNotifier`) con la lista delle spese da pagare, condiviso da Dashboard, Spese e modulo. I conti (totale del mese, riquadri, "in scadenza", gruppi) sono **funzioni pure** in `lib/spese/calcoli.dart`, facili da testare. `SchermataPrincipale` tiene la scheda attiva e la `BarraCasa`.

**Tecnologie:** Flutter 3.47.5, `supabase_flutter` 2.18.3, il kit UI (`lib/ui/kit.dart`), MCP Supabase (`execute_sql`, `apply_migration`, `get_advisors`).

**Spec:**
- [docs/specs/2026-11-27-assistente-casa-design.md](../specs/2026-11-27-assistente-casa-design.md): §7.3 (Spesa), §7.4 ("Da pagare questo mese", "Completare non cancella"), §7.5 (schermate 2, 3, 6 e la barra), §7.6 (fase 3).
- [docs/specs/2026-11-27-kit-ui-design.md](../specs/2026-11-27-kit-ui-design.md): §8.2–8.4, §8.7, §9.

**Modo di lavorare:** per questa fase lo sviluppatore ha chiesto di **andare avanti senza fermarsi** tra un passo e l'altro: le spiegazioni dei pezzi principali arrivano tutte insieme alla fine. 👤 indica i passi dello sviluppatore. Per l'SQL si caricano prima le skill `supabase` e `supabase-postgres-best-practices`. Push dopo ogni task.

## Vincoli globali

- **Kit UI:** si usano solo i pezzi di `lib/ui/kit.dart`. Niente `Color(0x…)` fuori da `lib/ui/colori.dart` e `lib/ui/categorie.dart` (c'è un test); colori da `CasaColori.of(context)`; misure da `Spazi`, `Raggi`, `Misure`; formati con `formattaImporto`, `formattaDataBreve`, `formattaDataLunga`, `formattaMese`.
- **Testo fino a 1,5×** senza overflow in ogni schermata nuova (test con `scala: 1.5`).
- **Sicurezza (come la Fase 2):** RLS attiva; `GRANT` espliciti solo ad `authenticated`, `revoke all` da `public` e `anon`; le funzioni `security definer` stanno in `private` con `set search_path = ''` e controllano la casa dell'utente; `get_advisors(security)` senza errori.
- **Migrazioni:** il file sta in `supabase/migrations/`, il test SQL in `supabase/tests/` dentro `begin … rollback`. Si itera con `execute_sql` e si usa `apply_migration` **solo** quando il test è verde.
- **Nomi:** la tabella in inglese (`expenses`), colonne, codice e testi in italiano.
- **Fuori da questa fase:** ricorrenza e `generata_da` (Fase 5), attività collegata e allegati (Fase 4). Le colonne si aggiungeranno nelle loro fasi.
- **Regole della spesa:**
  - titolo da 1 a 80 caratteri, senza spazi ai bordi;
  - importo maggiore di 0, al massimo 2 decimali e al massimo 99.999.999,99 € (`numeric(10,2)`);
  - note facoltative, al massimo 500 caratteri;
  - `scadenza` obbligatoria (`date`);
  - una spesa è **scaduta** se `scadenza` è **prima di oggi** (oggi non è scaduta);
  - **"Da pagare a {mese}"** = somma delle spese non pagate con `scadenza` fino all'ultimo giorno del mese corrente, comprese le scadute; con almeno un importo stimato il totale ha "~" (spec §7.4);
  - le somme si fanno **in centesimi interi**, così 0,10 + 0,20 fa 0,30.
- **Importo stimato:** in questa fase l'app non crea mai spese stimate (lo farà la ricorrenza nella Fase 5), ma le mostra con "~". Quando si modifica l'importo di una spesa stimata, `importo_stimato` torna a `false`; se si cambia solo il resto, resta com'è.
- **Dati:** in `order()` si scrive sempre `ascending:`; nessun dato personale nella repo; i commit usano l'email noreply.
- **Messaggi in italiano**, sempre gli stessi:

  | Situazione | Messaggio |
  |---|---|
  | titolo vuoto | "Inserisci il titolo" |
  | titolo troppo lungo | "Massimo 80 caratteri" |
  | importo vuoto, zero, non numerico, con più di 2 decimali o troppo grande | "Inserisci un importo valido" |
  | nessuna categoria | "Scegli una categoria" |
  | note troppo lunghe | "Massimo 500 caratteri" |
  | la spesa non c'è più (cancellata dall'altra persona) | "Spesa non trovata" |
  | salvata / pagata / eliminata | "Spesa salvata" / "Spesa pagata" / "Spesa eliminata" |
  | rete assente | "Nessuna connessione" |
  | qualsiasi altro errore | "Qualcosa è andato storto, riprova" |

## Possibili problemi da controllare

1. **Spese di un'altra casa:** un utente non deve vedere, modificare, cancellare né segnare come pagata una spesa di un'altra casa, né spostare una spesa in un'altra casa, né scrivere a mano `pagata_da`. Test SQL (Task 1).
2. **Confini di data:** la spesa che scade **oggi** non è scaduta; quella dell'ultimo giorno del mese entra nel totale, quella del primo giorno del mese dopo no; dicembre → gennaio cambia anno. Test (Task 3).
3. **Importi scritti male:** "1.083,90", "84.5", "12,345" (3 decimali), "0", "" e un importo enorme. Le somme non devono avere errori di arrotondamento. Test (Task 2, 3, 6).
4. **Doppio tocco** su "Salva" o "Segna come pagata": una sola chiamata. Test (Task 6).
5. **Rete assente durante il salvataggio:** il modulo resta aperto con i dati scritti e mostra il messaggio; se il caricamento della lista fallisce, compaiono l'errore e "Riprova". Test (Task 4, 6, 8).
6. **"Esci" dalle Impostazioni:** si torna al benvenuto, senza schermate rimaste sopra; con un altro account si vedono le spese della sua casa, non quelle di prima. Test (Task 5).

---

### Task 1: Tabella delle spese, RLS e RPC del pagamento (TDD con test SQL)

**File:**
- Test: `supabase/tests/expenses_test.sql`
- Crea: `supabase/migrations/20261128120000_expenses.sql`

**Interfacce:**
- **Tabella** `public.expenses`:
  - `id uuid pk default gen_random_uuid()`
  - `home_id uuid not null → homes on delete cascade`
  - `titolo text not null` check 1–80 caratteri e `= btrim(titolo)`
  - `importo numeric(10,2) not null check (importo > 0)`
  - `categoria text not null check in ('affitto','condominio','luce','gas','acqua','internet','manutenzione','altro')`
  - `scadenza date not null`
  - `importo_variabile boolean not null default false`, `importo_stimato boolean not null default false`
  - `note text null check (char_length(note) <= 500)`
  - `pagata_il timestamptz null`, `pagata_da uuid null → auth.users on delete set null`, check `pagata_da is null or pagata_il is not null`
  - `creata_da uuid null default auth.uid() → auth.users on delete set null`, `creata_il timestamptz not null default now()`
  - indici: `(home_id, scadenza)`, `(pagata_da)`, `(creata_da)`.
- **Policy** (tutte `to authenticated`, con `(select private.my_home_id())`): select, insert (`with check`), update (`using` + `with check`) e delete solo se `home_id` è la casa dell'utente.
- **Grant per colonna:** `select` e `delete` sulla tabella; `insert (home_id, titolo, importo, categoria, scadenza, importo_variabile, importo_stimato, note)`; `update (titolo, importo, categoria, scadenza, importo_variabile, importo_stimato, note)`. Così `home_id` non si cambia e il pagamento si scrive solo con le RPC.
- **RPC:**
  - `public.segna_pagata(p_id uuid) returns public.expenses` → `private.segna_pagata_impl`: se la spesa è della mia casa e non è pagata, `pagata_il = now()`, `pagata_da = auth.uid()`; se è già pagata la restituisce com'è.
  - `public.annulla_pagata(p_id uuid) returns public.expenses` → `private.annulla_pagata_impl`: rimette `pagata_il` e `pagata_da` a null (se è già da pagare, la restituisce com'è).
  - Errori: `'NON_AUTENTICATO'`, `'SPESA_NON_TROVATA'` (non esiste **oppure** è di un'altra casa: stesso errore, così non si scopre se esiste).

- [ ] **Passo 1: scrivere il test SQL** con lo stesso stile di `onboarding_test.sql` (utenti A e B nella stessa casa, C in un'altra; blocchi `do $$` con `raise exception 'FAIL n'`, alla fine `select 'OK'`). Casi:
  1. A inserisce "Affitto", 850, `affitto`, scadenza 1/12 → ok; `creata_da` = A, `pagata_il` null.
  2. B vede la spesa di A; C no (0 righe).
  3. C prova `update` e `delete` sulla spesa di A → 0 righe toccate.
  4. C prova a inserire una spesa con `home_id` della casa di A → errore RLS.
  5. A prova `update expenses set home_id = <casa di C>` → errore di permesso (colonna).
  6. A prova `update expenses set pagata_da = B` → errore di permesso (colonna).
  7. B chiama `segna_pagata` → `pagata_da` = B, `pagata_il` non null; una seconda chiamata restituisce la stessa riga senza cambiare `pagata_il`.
  8. C chiama `segna_pagata` e `annulla_pagata` sulla spesa di A → `SPESA_NON_TROVATA`; anche un id inesistente → `SPESA_NON_TROVATA`.
  9. A chiama `annulla_pagata` → `pagata_il` e `pagata_da` null.
  10. Importo 0, titolo "  x ", categoria "cibo", note di 501 caratteri → violazione del check.
  11. `anon` prova `select` → errore di permesso.
  12. A cancella la spesa → B non la vede più.
- [ ] **Passo 2:** `execute_sql` con `begin; <test>; rollback;` → errore `relation "public.expenses" does not exist`.
- [ ] **Passo 3:** scrivere la migrazione.
- [ ] **Passo 4:** `execute_sql` con `begin; <migrazione>; <test>; rollback;` → `OK`.
- [ ] **Passo 5:** `apply_migration` con nome `expenses`, poi di nuovo il test → `OK`.
- [ ] **Passo 6:** `get_advisors(security)` e `get_advisors(performance)` → nessun problema nuovo dovuto a `expenses`.
- [ ] **Passo 7: commit** `feat(db): tabella delle spese con RLS e RPC segna_pagata/annulla_pagata`

---

### Task 2: Modello `Spesa`, validatori e repository

**File:**
- Crea: `lib/spese/spesa.dart`, `lib/spese/spese_repository.dart`
- Modifica: `lib/core/app_exception.dart` (`SPESA_NON_TROVATA`), `lib/core/validators.dart`, `lib/ui/formati.dart` (`formattaMeseAnno`)
- Test: `test/spese/spesa_test.dart`, `test/core/validators_test.dart`, `test/core/app_exception_test.dart`, `test/ui/formati_test.dart`

**Interfacce:**
- ```dart
  class Spesa {
    const Spesa({required String id, required String titolo, required num importo,
      required CategoriaSpesa categoria, required DateTime scadenza,
      bool importoVariabile = false, bool importoStimato = false, String? note,
      DateTime? pagataIl, String? pagataDa});
    factory Spesa.fromJson(Map<String, dynamic> json);
    bool get pagata;                       // pagataIl != null
    bool scadutaIl(DateTime oggi);         // !pagata && scadenza < giorno di oggi
    int get centesimi;                     // (importo * 100).round()
  }

  /// Quello che l'utente scrive nel modulo.
  class BozzaSpesa {
    const BozzaSpesa({required String titolo, required num importo,
      required CategoriaSpesa categoria, required DateTime scadenza,
      bool importoVariabile = false, String? note});
    factory BozzaSpesa.da(Spesa s);
    Map<String, dynamic> toJson();         // scadenza 'yyyy-MM-dd', note vuote → null
  }

  abstract interface class SpeseRepository {
    Future<List<Spesa>> daPagare();        // pagata_il is null, order scadenza ascending
    Future<Spesa> crea(String homeId, BozzaSpesa bozza);
    /// [importoStimato]: il valore da salvare (vedi Vincoli: "Importo stimato").
    Future<Spesa> modifica(String id, BozzaSpesa bozza, {required bool importoStimato});
    Future<void> elimina(String id);       // 0 righe cancellate → AppException 'Spesa non trovata'
    Future<Spesa> segnaPagata(String id);  // rpc segna_pagata
    Future<Spesa> annullaPagata(String id);// rpc annulla_pagata
  }
  ```
  `scadenza` si legge con `DateTime.parse('2026-12-01')` (mezzanotte locale) e si scrive come `yyyy-MM-dd`; `pagata_il` si legge con `.toLocal()`. `modifica` senza righe restituite → "Spesa non trovata".
- `AppException.speseNonTrovata` = `AppException('Spesa non trovata')`, e `fromRpcMessage('SPESA_NON_TROVATA')` lo restituisce.
- Validatori in `lib/core/validators.dart`: `String? validaTitolo(String?)`, `String? validaImporto(String?)` (usa `leggiImporto`), `String? validaNote(String?)`, con i messaggi della tabella.
- `String formattaMeseAnno(DateTime)` → "Novembre 2026" (iniziale maiuscola: è un titolo di sezione).

- [ ] **Passo 1: test.**
  - `Spesa.fromJson` di una riga completa (con `importo: 84.5`, `pagata_il: '2026-11-03T09:00:00Z'`) ha i campi giusti; `categoria: 'luce'` → `CategoriaSpesa.luce`.
  - `scadutaIl`: scadenza 25/11, oggi 26/11 alle 00:01 → true; scadenza 26/11, oggi 26/11 alle 23:59 → false; pagata → false.
  - `centesimi` di 0.1 → 10; di 1083.9 → 108390.
  - `BozzaSpesa(... scadenza: DateTime(2026, 2, 3), note: '  ').toJson()` → `'scadenza': '2026-02-03'`, `'note': null`, `'categoria': 'luce'`, titolo e note senza spazi ai bordi.
  - `validaImporto`: `''`, `'0'`, `'abc'`, `'12,345'`, `'100000000'` → "Inserisci un importo valido"; `'1.083,90'` e `'84.5'` → null.
  - `validaTitolo('   ')` → "Inserisci il titolo"; 81 caratteri → "Massimo 80 caratteri". `validaNote` con 501 caratteri → "Massimo 500 caratteri", con null → null.
  - `AppException.fromRpcMessage('SPESA_NON_TROVATA').messaggio == 'Spesa non trovata'`.
  - `formattaMeseAnno(DateTime(2026, 11, 5)) == 'Novembre 2026'`.
- [ ] **Passo 2:** `flutter test test/spese test/core test/ui/formati_test.dart` → FAIL.
- [ ] **Passo 3:** implementare (anche `SupabaseSpeseRepository`, con `traduciErrori`; non ha test unitari: si prova nel Task 9).
- [ ] **Passo 4:** `flutter test` e `flutter analyze` → verdi.
- [ ] **Passo 5: commit** `feat: modello Spesa, validatori e repository delle spese`

---

### Task 3: I conti del mese (funzioni pure)

**File:**
- Crea: `lib/spese/calcoli.dart`
- Test: `test/spese/calcoli_test.dart`

**Interfacce:**
- ```dart
  class RiepilogoMese { final int centesimi; final bool stimato; final int spese; final int scadute; final int stimate; num get totale; }
  RiepilogoMese riepilogoMese(List<Spesa> spese, DateTime oggi);

  class RiepilogoCategoria { final CategoriaSpesa categoria; final int centesimi; final int spese; final bool stimata; final bool scaduta; final DateTime primaScadenza; num get totale; }
  /// Solo le categorie con spese entro fine mese, ordinate per la scadenza più vicina.
  List<RiepilogoCategoria> riquadriDelMese(List<Spesa> spese, DateTime oggi);

  /// Al massimo [quante] spese non pagate: prima le scadute, poi per scadenza.
  List<Spesa> inScadenza(List<Spesa> spese, {int quante = 3});

  /// Gruppi per la schermata Spese, nell'ordine in cui si mostrano.
  List<(DateTime mese, List<Spesa>)> perMese(List<Spesa> spese);          // mese = primo del mese, crescente
  List<(CategoriaSpesa, List<Spesa>)> perCategoria(List<Spesa> spese);    // per scadenza più vicina
  ```
  Tutte ignorano le spese pagate. A parità di scadenza l'ordine è per titolo, così la lista non "salta".
- "Fine mese" = l'ultimo giorno del mese di `oggi` (`DateTime(oggi.year, oggi.month + 1, 0)`).

- [ ] **Passo 1: test** (oggi = 26/11/2026 salvo dove scritto):
  - lista vuota → `centesimi 0`, `spese 0`, `stimato false`;
  - scaduta il 25/10 + 30/11 + 1/12 → nel totale le prime due, `scadute 1`, `spese 2`;
  - oggi = 31/12/2026: la spesa del 31/12 entra, quella dell'1/1/2027 no;
  - una spesa stimata → `stimato true`, `stimate 1`;
  - 0,10 + 0,20 → `centesimi 30` (Possibili problemi 3);
  - una spesa pagata non conta mai;
  - `riquadriDelMese`: luce (28/11) e affitto (1/11, scaduta) → `[affitto, luce]`, affitto con `scaduta true`; una categoria con spese solo a dicembre non c'è;
  - `inScadenza` con 5 spese → 3, la scaduta per prima;
  - `perMese`: spese di novembre e gennaio → due gruppi in quell'ordine, chiavi `DateTime(2026, 11)` e `DateTime(2027, 1)`;
  - `perCategoria`: ordine per la scadenza più vicina della categoria.
- [ ] **Passo 2:** FAIL. **Passo 3:** implementare. **Passo 4:** verdi + analyze.
- [ ] **Passo 5: commit** `feat: conti del mese per dashboard e spese`

---

### Task 4: `SpeseController` (TDD con fake)

**File:**
- Crea: `lib/spese/spese_controller.dart`
- Modifica: `test/fakes.dart` (`FakeSpeseRepository`)
- Test: `test/spese/spese_controller_test.dart`

**Interfacce:**
- ```dart
  class SpeseController extends ChangeNotifier {
    SpeseController({required SpeseRepository repository, required String homeId, DateTime Function() adesso = DateTime.now});
    List<Spesa> get spese;          // da pagare, ordinate per scadenza
    bool get caricamento;           // true finché la prima lettura non finisce
    String? get errore;             // errore dell'ultima lettura
    DateTime get oggi;              // adesso()
    Future<void> carica();
    Future<Spesa> crea(BozzaSpesa bozza);
    Future<Spesa> modifica(Spesa spesa, BozzaSpesa bozza);
    Future<void> elimina(Spesa spesa);
    Future<Spesa> segnaPagata(Spesa spesa);
    Future<Spesa> annullaPagata(Spesa spesa);
  }
  ```
- Le scritture **lanciano** `AppException` (la schermata mostra il messaggio) e, se riescono, aggiornano `spese` senza rileggere tutto: `crea`/`modifica` inseriscono o sostituiscono e riordinano; `elimina`/`segnaPagata` tolgono; `annullaPagata` rimette.
- `modifica` calcola `importoStimato = spesa.importoStimato && bozza.importo == spesa.importo` (Vincoli: "Importo stimato").
- `carica` con errore: `errore = messaggio`, la lista di prima resta.
- `FakeSpeseRepository`: lista in memoria, contatori per metodo, `errore` per le scritture ed `erroreLettura`, `attesa` (`Completer`) come gli altri fake.

- [ ] **Passo 1: test:**
  - `carica` → `caricamento` da true a false e lista ordinata per scadenza;
  - `carica` con `erroreLettura = AppException.nessunaConnessione` → `errore == 'Nessuna connessione'`;
  - `crea` → la spesa nuova è nella lista, in ordine;
  - `crea` con `errore` → lancia `AppException`, lista invariata;
  - `modifica` di una spesa stimata cambiando solo il titolo → `importoStimato true` passato al repository; cambiando l'importo → `false`;
  - `segnaPagata` → la spesa esce dalla lista; `annullaPagata` → rientra.
- [ ] **Passo 2:** FAIL. **Passo 3:** implementare. **Passo 4:** verdi + analyze.
- [ ] **Passo 5: commit** `feat: SpeseController con la lista delle spese da pagare`

---

### Task 5: Lo scheletro dell'app, i segnaposto e le Impostazioni

**File:**
- Crea: `lib/principale/schermata_principale.dart`, `lib/principale/in_arrivo.dart`, `lib/impostazioni/impostazioni_page.dart`, `lib/dashboard/dashboard_page.dart` (per ora solo il `Saluto`)
- Modifica: `lib/app.dart`, `lib/main.dart`, `test/app_test.dart`
- Cancella: `lib/home/home_page.dart`
- Test: `test/principale/schermata_principale_test.dart`, `test/impostazioni/impostazioni_page_test.dart`

**Interfacce:**
- `CasaApp({super.key, required bool supabaseConfigured, OnboardingController? controller, SpeseRepository? spese, DateTime Function() adesso = DateTime.now})`: al passo `completato` mostra `SchermataPrincipale(key: ValueKey(casa.id), …)`. La chiave fa ricreare lo `SpeseController` quando cambia la casa (Possibili problemi 6).
- `SchermataPrincipale({required OnboardingController onboarding, required SpeseRepository repository, DateTime Function() adesso})`: `StatefulWidget` che crea lo `SpeseController` (e chiama `carica()`), tiene `SchedaCasa attiva` e `CategoriaSpesa? filtro`. Scaffold trasparente con `extendBody: true`, `SfondoCasa`, `IndexedStack` delle 4 schede e `BarraCasa` come `bottomNavigationBar`. Il + apre `mostraFoglioScelta`: **Spesa** → `ModificaSpesaPage` (Task 6); **Attività** → scheda Attività.
- `InArrivo({required SchedaCasa scheda})`: titolo della scheda (`headlineSmall`) e `StatoVuoto(icona: scheda.icona, frase: 'In arrivo')`.
- `ImpostazioniPage({required OnboardingController controller})`: `SfondoCasa` + `IntestazioneCasa('Impostazioni', onIndietro)`; avatar grande (foto con URL firmato, come la vecchia Home) e nome; `RigaImpostazione(icona: home_rounded, testo: 'Casa', valore: nome della casa)`; `CardCodiceInvito` con "Copia" (SnackBar "Codice copiato"); pulsante "Esci". Dopo `esci()` riuscito: `Navigator.popUntil(isFirst)`.
- `main()` passa `SupabaseSpeseRepository(client)`.

- [ ] **Passo 1: test.**
  - `app_test.dart`: i test di "completato" passano un `FakeSpeseRepository`; "nome, casa e codice", "Copia" ed "Esci" diventano: si tocca **Impostazioni** (tooltip) e lì si vedono "Danila", "Casa Rossi" e "Codice invito: ABCD2345"; "Esci" porta a "Benvenuto a Casa" senza `ImpostazioniPage` sopra.
  - Dopo "Esci" e l'accesso con un altro account (casa `h2`), `FakeSpeseRepository.daPagareChiamate` aumenta (nuovo controller).
  - `SchermataPrincipale`: si parte da Home ("Bentornato,"); toccare "Spese", "Attività", "Storico" cambia scheda (Attività e Storico mostrano "In arrivo"); + → "Attività" → scheda Attività.
  - Con `scala: 1.5` nessun overflow in Impostazioni.
- [ ] **Passo 2:** FAIL. **Passo 3:** implementare (la scheda Spese per ora è `InArrivo`, il + "Spesa" non fa niente finché non c'è il Task 6). **Passo 4:** verdi + analyze.
- [ ] **Passo 5: commit** `feat: barra in basso, segnaposto e Impostazioni al posto della Home provvisoria`

---

### Task 6: Aggiungi / Modifica spesa

**File:**
- Crea: `lib/spese/modifica_spesa_page.dart`
- Modifica: `lib/principale/schermata_principale.dart` (il + "Spesa" apre la pagina)
- Test: `test/spese/modifica_spesa_page_test.dart`

**Interfacce:**
- `ModificaSpesaPage({required SpeseController controller, Spesa? spesa})`: `spesa == null` → "Nuova spesa", altrimenti "Modifica spesa".
  - `SfondoCasa`, `IntestazioneCasa` con indietro e, in modifica, il cestino (`IconButton` con tooltip "Elimina").
  - campi: "Titolo" (`validaTitolo`), `CampoImporto` (`validaImporto`), `SelettoreCategoria` (errore "Scegli una categoria" sotto, in `erroreTesto`), "Scadenza" (riga con `formattaDataLunga`, apre `scegliData`; per una spesa nuova parte da oggi), `Switch` "Importo variabile" con la frase "Per esempio la luce: cambia ogni volta", "Note" (facoltative, `validaNote`).
  - in fondo "Salva" (`FilledButton` + `EtichettaPulsante`); in modifica anche "Segna come pagata" (`OutlinedButton`).
  - **Salva:** valida, chiama `crea` o `modifica`, poi `pop` e SnackBar "Spesa salvata". Con errore resta aperta e mostra il messaggio (`MessaggioErrore`).
  - **Segna come pagata:** chiama `segnaPagata`, poi `pop` e SnackBar "Spesa pagata" con l'azione **"Annulla"**, che apre `mostraDialogoConferma(titolo: 'Annullare il pagamento?', frase: 'La spesa torna tra quelle da pagare.', azione: 'Annulla pagamento')` e, se confermato, chiama `annullaPagata`. *(Senza lo Storico, la SnackBar è l'unico posto dove si annulla; nella Fase 4 lo Storico ne aggiungerà un altro.)*
  - **Elimina:** `mostraDialogoConferma(titolo: 'Eliminare la spesa?', frase: '«{titolo}» verrà cancellata per sempre.', azione: 'Elimina', distruttiva: true)` → `elimina`, `pop`, SnackBar "Spesa eliminata".
  - Mentre una richiesta è in corso tutti i pulsanti sono disabilitati (Possibili problemi 4).
- Le SnackBar si mostrano con lo `ScaffoldMessenger` della schermata sotto, preso **prima** del `pop`.

- [ ] **Passo 1: test:**
  - "Salva" a modulo vuoto → "Inserisci il titolo", "Inserisci un importo valido", "Scegli una categoria"; `creaChiamate == 0`;
  - "Bolletta luce", "84,50", Luce → `crea` una volta con importo 84.5, categoria luce, scadenza = oggi del controller; la pagina si chiude e compare "Spesa salvata";
  - doppio tocco veloce su "Salva" con `attesa` → una sola chiamata;
  - `errore = AppException.nessunaConnessione` → resta aperta, si vede "Nessuna connessione" e il titolo scritto;
  - in modifica i campi sono già compilati; cambiare il titolo e salvare → `modifica` con il titolo nuovo;
  - "Segna come pagata" → `segnaPagataChiamate 1`, SnackBar "Spesa pagata"; "Annulla" → dialogo → "Annulla pagamento" → `annullaPagataChiamate 1`;
  - cestino → "Elimina" → `eliminaChiamate 1`; "Annulla" nel dialogo → 0;
  - con `scala: 1.5` nessun overflow.
- [ ] **Passo 2:** FAIL. **Passo 3:** implementare. **Passo 4:** verdi + analyze.
- [ ] **Passo 5: commit** `feat: aggiungi, modifica, paga ed elimina una spesa`

---

### Task 7: Schermata Spese

**File:**
- Crea: `lib/spese/spese_page.dart`
- Modifica: `lib/principale/schermata_principale.dart` (scheda Spese + filtro)
- Test: `test/spese/spese_page_test.dart`

**Interfacce:**
- `SpesePage({required SpeseController controller, CategoriaSpesa? filtro, required VoidCallback onTogliFiltro, required ValueChanged<Spesa> onApri, required VoidCallback onAggiungi})`:
  - titolo "Spese" (`headlineSmall`);
  - `SegmentedButton` "Per mese" / "Per categoria" (si parte da "Per mese");
  - con `filtro`: una `InputChip` con il nome della categoria e la ✕ (`onDeleted: onTogliFiltro`), e solo le spese di quella categoria;
  - gruppi con `IntestazioneSezione`: per mese il titolo è `formattaMeseAnno`, per categoria l'etichetta; a destra il totale del gruppo (`formattaImporto`, "~" se c'è una stimata) come testo, non come pulsante;
  - una `RigaSpesa` per spesa: `stato` `scaduta` se `scadutaIl(oggi)`, `stimata` da `importoStimato`; il tocco chiama `onApri`;
  - vuoto: `StatoVuoto(icona: euro_rounded, frase: 'Nessuna spesa da pagare', azione: 'Aggiungi spesa')`; con il filtro la frase è "Nessuna spesa di {categoria} da pagare";
  - caricamento: 3 `Scheletro` alti come una riga; errore: `MessaggioErrore` + "Riprova";
  - `RefreshIndicator` che chiama `carica()`; padding in basso per non finire sotto la barra.
- In `SchermataPrincipale`, `onApri` apre `ModificaSpesaPage(spesa: …)`.

- [ ] **Passo 1: test:**
  - spese di novembre e gennaio → "Novembre 2026" prima di "Gennaio 2027";
  - "Per categoria" → titoli "Affitto" e "Luce" nell'ordine della scadenza;
  - una spesa scaduta mostra "Scaduta il 25 nov";
  - una stimata mostra "~84,00 €";
  - con `filtro: luce` si vede solo la luce e la chip "Luce"; la ✕ chiama `onTogliFiltro`;
  - lista vuota → "Nessuna spesa da pagare"; "Aggiungi spesa" chiama `onAggiungi`;
  - `erroreLettura` → "Nessuna connessione" e "Riprova";
  - con `scala: 1.5` nessun overflow.
- [ ] **Passo 2:** FAIL. **Passo 3:** implementare. **Passo 4:** verdi + analyze.
- [ ] **Passo 5: commit** `feat: schermata Spese per mese e per categoria`

---

### Task 8: Dashboard

**File:**
- Modifica: `lib/dashboard/dashboard_page.dart`, `lib/principale/schermata_principale.dart`
- Test: `test/dashboard/dashboard_page_test.dart`

**Interfacce:**
- `DashboardPage({required String nome, required SpeseController controller, required VoidCallback onImpostazioni, required ValueChanged<CategoriaSpesa> onCategoria, required VoidCallback onVediSpese, required ValueChanged<Spesa> onApri})`:
  - `Saluto(nome, onImpostazioni)`;
  - `CardTotale` da `riepilogoMese(controller.spese, controller.oggi)`;
  - `GrigliaBento` di `RiquadroCategoria` da `riquadriDelMese`, il tocco chiama `onCategoria` (la scheda Spese si apre filtrata); se è vuota non si mostra niente (la card dice già "Tutto pagato 🎉");
  - `IntestazioneSezione('In scadenza', azione: 'Vedi tutte', onAzione: onVediSpese)` + fino a 3 `RigaSpesa` da `inScadenza`; se non ce ne sono, una frase "Nessuna spesa in scadenza";
  - `IntestazioneSezione('Da fare')` + `StatoVuoto(icona: task_alt_rounded, frase: 'In arrivo')` (Fase 4);
  - caricamento: `Scheletro` della card (alto 150) e di 2 riquadri; errore: `MessaggioErrore` + "Riprova";
  - `RefreshIndicator` e padding in basso per la barra.

- [ ] **Passo 1: test** (oggi 26/11/2026):
  - con affitto 850 (1/11, scaduto), luce stimata 84 (28/11) e gas 40 (5/12): "Da pagare a novembre", "~934,00 €", chip "1 scaduta", "2 spese", "1 stimata"; riquadri Affitto e Luce (non Gas); badge "Scaduta";
  - "In scadenza" mostra al massimo 3 righe, la prima è l'affitto;
  - toccare il riquadro Luce chiama `onCategoria(luce)`; in `SchermataPrincipale` si apre la scheda Spese con la chip "Luce";
  - "Vedi tutte" → scheda Spese;
  - nessuna spesa → "0,00 €" e "Tutto pagato 🎉";
  - `erroreLettura` → "Riprova", e toccandolo con la rete tornata si vede il totale;
  - con `scala: 1.5` nessun overflow (il bento è a una colonna).
- [ ] **Passo 2:** FAIL. **Passo 3:** implementare. **Passo 4:** verdi + analyze.
- [ ] **Passo 5: commit** `feat: dashboard con totale, riquadri e spese in scadenza`

---

### Task 9: Prova completa nel browser e chiusura

- [ ] **Passo 1:** `flutter test`, `flutter analyze` e `flutter build web --dart-define-from-file=env/dev.json` (solo per vedere che compila) → verdi.
- [ ] **Passo 2:** avviare la configurazione `app` di `.claude/launch.json` (porta 8080) nel browser integrato.
- [ ] **Passo 3 👤:** l'accesso. Le credenziali le scrive solo lo sviluppatore.
- [ ] **Passo 4:** prova: aggiungi tre spese (una scaduta, una entro fine mese, una a gennaio) → totale, riquadri e "In scadenza" giusti; tocca un riquadro → Spese filtrata; "Per categoria"; modifica l'importo; "Segna come pagata" → "Annulla"; elimina; Impostazioni → codice ed "Esci". Ingrandisci il testo e prova il tema chiaro.
- [ ] **Passo 5:** `execute_sql` → le spese di prova appartengono alla casa giusta; poi si cancellano le spese di prova (👤 solo se lo sviluppatore vuole).
- [ ] **Passo 6:** revisione finale (un revisore su opus), correzioni Critical/Important in TDD, CI verde su `main`.

---

**Fine della Fase 3:** l'app ha la Dashboard, le Spese con il loro CRUD, il pagamento con l'annullamento, la barra in basso e le prime Impostazioni. La prossima è la **Fase 4 "Attività, Storico e allegati"**.
