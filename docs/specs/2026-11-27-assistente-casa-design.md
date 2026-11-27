# Assistente di Casa: documento di progetto

Data: 27/11/2026 · Versione: 2 · Stato: bozza da approvare

> Nome dell'app provvisorio: **"Casa"**. Si può cambiare in qualsiasi momento.
>
> Nel testo, *"(scelta del designer)"* indica una decisione proposta da Claude e non chiesta esplicitamente dallo sviluppatore: va controllata durante la lettura.

## 1. Perché la facciamo

- **Uso reale:** un "aiuto digitale" per la vita di casa. Sapere quanto e quando pagare (affitto, condominio, bollette), tenere le cose da fare e ritrovare quello che è già stato fatto o pagato, per esempio la fattura dell'idraulico.
- **Imparare:** lo sviluppatore è un junior che sta imparando Flutter e vuole diventare mobile developer. L'app è anche un progetto di studio e di portfolio (repo pubblica).
- **Condivisa:** la usano due persone che vivono insieme (lo sviluppatore e la sua ragazza).
- **Anche per la famiglia:** il padre dello sviluppatore (con un telefono Android) potrà usarla con **la sua casa**, separata.

## 2. Obiettivi

1. **Spese di casa:** registrare affitto, condominio, bollette e interventi (es. l'idraulico) con importo e scadenza, e vedere quanto c'è da pagare nel mese.
2. **Attività:** le cose da fare in casa.
3. **Dashboard:** una schermata principale con le spese in scadenza e le attività aperte.
4. **Storico consultabile:** ritrovare spese pagate e attività fatte, con la ricevuta o la fattura allegata (foto o PDF).
5. **Casa condivisa:** tutte e due le persone vedono e modificano gli stessi dati.
6. **Accesso comodo e sicuro:** onboarding semplice e sblocco con **Face ID** sull'app iPhone.

## 3. Cosa NON facciamo (per ora)

- Nessuna pubblicazione sull'App Store.
- L'app **non paga** niente e non si collega alla banca: **registra** soltanto.
- Nessuna lettura automatica delle bollette (OCR).
- Nessun grafico o budget avanzato: solo il totale del mese.
- Una sola casa per utente.
- Nessuna pubblicazione sul Play Store (per ora l'APK si installa direttamente).
- **Niente modalità offline:** l'app funziona solo con internet. Senza connessione mostra un messaggio chiaro ("Nessuna connessione") e non salva niente in locale. *(Scelta del designer: l'offline richiederebbe un database locale e la sincronizzazione tra due utenti.)*
- **Niente login con numero di telefono:** gli SMS si pagano tramite un servizio esterno. Si usa l'email.
- **Rinviati a fasi future** (vedi 7.6): **Documenti e garanzie** (una terza entità per contratti, garanzie, manuali) e **autenticazione a due fattori (2FA) con codici TOTP**.

## 4. Cosa sarebbe un fallimento (anche se l'app "funziona")

- **Dati personali nella repo pubblica:** spese, nomi, foto e ricevute devono stare solo su Supabase, mai nel codice o nella repo.
- **Segreti nella repo:** nessuna password o chiave privata. Nell'app va solo la chiave *publishable* di Supabase, che è pubblica per natura.
- **Dati visibili ad altri:** ognuno deve vedere **solo** i dati della propria casa. Lo garantiscono le regole Row Level Security (RLS) su ogni tabella e sullo storage.
- **Codice che lo sviluppatore non capisce:** il codice si scrive **un pezzo alla volta**, con una spiegazione per ogni pezzo e una conferma dello sviluppatore prima di andare avanti.

## 5. Vincoli

- **Solo Windows, nessun Mac.** Flutter e Node.js sono già installati sul PC.
- **Due iPhone** (sviluppatore e ragazza) e **un Android** (padre).
- **Android:** l'APK si compila **direttamente sul PC Windows** e si installa mandando il file, senza scadenza.
- **Build iOS nel cloud:** GitHub Actions con un runner macOS crea un `.ipa` **non firmato**, nello stesso modo in cui lo faceva il progetto Concat.
- **Installazione su iPhone (sviluppatore):** sideloading da Windows (Sideloadly o AltStore) con un Apple ID gratuito. L'app scade dopo 7 giorni e va rinnovata, con un massimo di 3 app installate in questo modo.
- **Repo GitHub pubblica:** i minuti su macOS di GitHub Actions sono gratuiti.
- **Supabase, piano gratuito:** circa 500 MB di database e 1 GB di storage. Il progetto va **in pausa dopo circa 1 settimana senza utilizzo** e si riattiva dal pannello.
- **Lingua dell'app:** italiano. **Valuta:** euro.

## 6. Approcci considerati

### 6.1 Distribuzione: scelta la **Strada A**

| Strada | Come | Pro | Contro |
|---|---|---|---|
| **A ✅** | App nativa (sideloading) per lo sviluppatore, **versione web** (Flutter web) per la ragazza | Gratis, si impara la distribuzione mobile vera, lei non deve installare nulla | Sul web niente Face ID e notifiche meno affidabili; il sideloading va rinnovato ogni 7 giorni |
| B | Solo versione web per tutti e due | La più semplice | Non insegna lo sviluppo mobile, che è l'obiettivo |
| C | Apple Developer Program (99 €/anno) con TestFlight per tutti e due | Esperienza professionale, build valide 90 giorni | Costa |

**Scelta: A.** Si può passare a C più avanti senza cambiare il codice.

### 6.2 Backend: scelto **Supabase**

| | Supabase ✅ | Firebase |
|---|---|---|
| Database | PostgreSQL (SQL, relazionale) | NoSQL a documenti |
| Totali per mese o categoria | Una query semplice | Più scomodi |
| Storage delle ricevute | Incluso nel piano gratuito | Per i progetti nuovi serve il piano a consumo (con carta) |
| 2FA TOTP (per il futuro) | Supportata | Supportata |

**Scelta: Supabase.** I dati sono tabellari (importi, date, categorie) e il SQL è una competenza utile anche per il lavoro.

### 6.3 Modello dei dati: scelte le **entità separate**

| Approccio | Pro | Contro |
|---|---|---|
| Una sola entità "Voce" che fa da spesa e da cosa da fare | Meno codice | **Scartato dallo sviluppatore:** non si capisce a colpo d'occhio a cosa appartiene un dato |
| **Entità separate `Spesa` e `Attività` ✅** | Ogni dato ha il suo posto e i suoi campi, ed è più chiaro | Lo Storico deve unire due liste diverse |

Lo **Storico** non è un'entità: è una **vista** che mostra insieme le spese pagate e le attività fatte.

## 7. Decisioni prese

### 7.1 Tecnologia
- **Flutter (Dart):** un solo codice per **iOS**, **Android** e **web**. Ogni pacchetto che richiede configurazioni per piattaforma (permessi, `local_auth`…) si configura **per iOS e Android nella stessa fase** in cui viene aggiunto.
- **Supabase:** Auth (login), database Postgres e Storage (ricevute, fatture, foto profilo), con il pacchetto ufficiale `supabase_flutter`.
- **Web** pubblicato su **GitHub Pages**.
- **`.ipa` iOS** creato da **GitHub Actions** (`runs-on: macos-*`) con `flutter build ios --release --no-codesign`, impacchettato come `Payload/Runner.app` e caricato come artifact o release. Il workflow va **scritto da zero**: di Concat (che è in Rust) riusiamo solo l'idea, non il file.

### 7.2 Accesso e sicurezza
- **Login con email e password**, con **registrazione dentro l'app** (fa parte dell'onboarding, vedi 7.4).
  - **Conferma dell'email disattivata** su Supabase. *(Scelta del designer: così non servono deep link né il servizio email, che nel piano gratuito ha limiti stretti.)*
  - **Rischio accettato** *(scelta del designer, da confermare)*: chi trova la versione web potrebbe registrarsi. Non vedrebbe nulla della vostra casa (grazie alle regole RLS), ma occuperebbe un po' di spazio gratuito. Se diventasse un problema, si chiude più avanti.
- **Face ID** sull'app iPhone, e **impronta o sblocco con il viso** sull'app Android, con il pacchetto `local_auth` (su Android `MainActivity` deve estendere `FlutterFragmentActivity`):
  - si attiva o si disattiva dall'onboarding o dalle Impostazioni;
  - quando è attivo, l'app chiede Face ID **all'apertura** e **quando torna in primo piano**;
  - se Face ID non riesce, si può usare il **codice del telefono** *(scelta del designer)*;
  - in `Info.plist` serve la frase `NSFaceIDUsageDescription` (es. "Usiamo Face ID per proteggere i dati di casa");
  - sul **web** il Face ID non c'è: la sessione resta ricordata dal browser.

### 7.3 Dati (concetti, non schema definitivo)
- **Profilo:** collegato all'utente di Supabase Auth, con `nome` e `foto` (facoltativa, in Storage).
- **Casa:** `nome` e `codice_invito`.
- **Membro:** collega un utente a una Casa.
- **Spesa**, appartiene a una Casa:
  - `titolo`
  - `importo`
  - `categoria`: affitto, condominio, luce, gas, acqua, internet, **manutenzione**, altro
  - `scadenza` (obbligatoria)
  - `ricorrenza`: nessuna, mensile, bimestrale, trimestrale, annuale
  - `importo_variabile` (sì/no: per esempio la luce sì, l'affitto no)
  - `importo_stimato` (sì/no: l'importo è stato copiato da una spesa precedente e non è ancora quello vero)
  - `stato`: da pagare oppure pagata, con `pagata_il` e `pagata_da` (il membro che ha pagato)
  - `attivita_collegata` (facoltativa, vedi sotto)
  - `generata_da` (la spesa ricorrente che l'ha creata, se esiste)
  - `note`
- **Attività**, appartiene a una Casa:
  - `titolo`
  - `descrizione`
  - `scadenza` (facoltativa)
  - `stato`: da fare oppure fatta, con `fatta_il` e `fatta_da`
  - *(Scelta del designer: niente ricorrenza per le attività nella prima versione.)*
- **Allegato:** foto o PDF collegato a **una Spesa oppure a un'Attività**, salvato in Supabase Storage.
- **Collegamento Spesa ↔ Attività** *(scelta del designer)*: una spesa può indicare l'attività da cui nasce. Esempio: l'attività "Riparare il rubinetto" e la spesa "Idraulico, 120 €" con la fattura allegata. Nello Storico, aprendo l'attività si vede anche la spesa collegata.

### 7.4 Comportamenti
- **Onboarding** (prima apertura):
  1. Benvenuto
  2. **Accedi** (se hai già un account) oppure **Crea account** (email e password)
  3. Il tuo **nome**
  4. **Foto** del profilo (facoltativa, c'è il pulsante "Salta")
  5. **"Crea casa"** oppure **"Entra con un codice"**: finché non si sceglie, non si può fare altro
  6. (solo iPhone) **"Vuoi usare Face ID?"** Sì / No

  Chi esce a metà riprende dal primo passo non completato.
- **Casa e membri** *(scelte del designer)*:
  - Il codice di invito è di **8 caratteri**, si può **rigenerare** dalle Impostazioni (il vecchio smette di valere) e non scade.
  - Un membro può **uscire** dalla casa; chi l'ha creata non può essere rimosso.
  - L'ingresso con codice avviene tramite una **funzione sul database** (RPC). Le regole RLS non permettono di aggiungersi a una casa in nessun altro modo.
- **Spese ricorrenti** *(scelte del designer)*:
  - La ricorrenza è salvata **sulla spesa stessa**: niente tabella "serie" separata.
  - Quando una spesa ricorrente viene segnata come pagata, si crea la spesa successiva. Copia titolo, categoria, ricorrenza, `importo_variabile` e importo. **Non** copia note, allegati, "pagata da" e attività collegata.
  - Se `importo_variabile` = sì, la copia ha `importo_stimato` = sì e l'app mostra l'importo come stimato ("~84 €"). Quando l'utente inserisce l'importo vero, torna a no.
  - **Nuova scadenza** = la vecchia scadenza più l'intervallo. Se il giorno non esiste nel mese (es. il 31 a febbraio), si usa l'ultimo giorno del mese.
  - **Annullare il "pagata":** se la spesa generata è ancora da pagare, l'app chiede conferma e la cancella. Se è già pagata, resta com'è.
  - **Fermare una ricorrenza:** si modifica la spesa aperta e si mette `ricorrenza` = nessuna.
  - **Modificare una spesa aperta** (es. l'affitto che aumenta) vale anche per le copie future.
- **"Da pagare questo mese":** la somma delle spese **non ancora pagate** con scadenza entro la fine del mese corrente, comprese quelle **già scadute**. Gli importi stimati sono inclusi, e se ce n'è almeno uno il totale si mostra con "~".
- **Completare non cancella:** spese pagate e attività fatte passano nello **Storico**.

### 7.5 Schermate
1. **Onboarding** (vedi 7.4)
2. **Dashboard:** totale da pagare nel mese, spese in scadenza (con le scadute evidenziate) e attività aperte.
3. **Spese:** le spese da pagare, divise per mese o per categoria.
4. **Attività:** le attività aperte.
5. **Storico:** spese pagate e attività fatte insieme, con **ricerca per testo** e **filtri** per tipo (spesa o attività), categoria e periodo. Il dettaglio mostra gli allegati e il collegamento spesa ↔ attività.
6. **Aggiungi / Modifica Spesa** e **Aggiungi / Modifica Attività**
7. **Impostazioni:** profilo (nome, foto), casa (nome, membri, codice di invito), Face ID on/off, logout.

Navigazione con una barra in basso: Home · Spese · Attività · Storico. Il pulsante **+** chiede "Spesa o Attività?". Le Impostazioni si aprono da un'icona in alto.

### 7.6 Fasi di sviluppo (ognuna termina con un'app funzionante)
0. **Preparazione:** repo GitHub pubblica, progetto Flutter, progetto Supabase.
1. **"Ciao telefono":** un'app minima, GitHub Actions che crea l'`.ipa`, il **primo sideloading** e il primo **APK Android** compilato sul PC. *(Anticipata dal designer: i problemi di iOS emergono subito e non dopo aver costruito tutto.)*
2. **Onboarding:** account, profilo con foto e "Crea casa / Entra con un codice".
3. **Spese e Dashboard**, con il CRUD (crea, leggi, modifica, cancella) delle spese.
4. **Attività, Storico e allegati**, provati **anche sull'iPhone** (fotocamera, permessi, PDF).
5. **Spese ricorrenti.**
6. **Face ID.**
7. **Casa condivisa:** la ragazza entra con il codice, e la versione web viene pubblicata su GitHub Pages.
8. **Notifiche locali delle scadenze** (app native iOS e Android). *Rinviabile.*
9. **2FA con codici TOTP**, che l'app Password di iPhone può conservare e compilare. *Facoltativa.*
10. **Documenti e garanzie:** una terza entità per contratti, garanzie e manuali. *Futura.*

Durante lo sviluppo l'app si prova soprattutto in **Chrome** sul PC (ed eventualmente sull'emulatore Android). **Le build per i telefoni (APK e `.ipa`) e le release si fanno solo quando lo sviluppatore lo chiede**, non alla fine di ogni fase *(decisione dello sviluppatore, 27/11: rallentavano troppo lo sviluppo)*. I workflow restano pronti: `ios.yml` parte solo a mano o con un tag `v*`.

## 8. Lasciato a chi costruisce

- Gestione dello stato (per esempio Riverpod o Provider), struttura delle cartelle, tema grafico.
- Schema SQL preciso, migrazioni e testo delle regole RLS (rispettando il punto 4).
- Strategia di test.
- Dettagli grafici delle schermate.
