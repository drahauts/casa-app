# Attività come modulo separato dal Wallet

Data: 2026-12-03 · Branch: `feature/attivita-modulo` (parte da
`refactor/fondamenta-architettura`) · Regole: P5, P6, A1, A2, A5, A7, P7, U1, U4, U6

## Obiettivo

Oggi il modulo Attività della Home apre il Wallet sulla scheda Attività (il
"ponte" temporaneo). Con questo task Attività diventa una destinazione a sé,
con il suo indirizzo `/attivita`, come chiedono P5/P6 e A5. Il Wallet resta
il modulo delle spese.

## Cosa cambia

### 1. La destinazione `/attivita`

- `DestinazioneCasa` ha una voce in più: `attivita('/attivita')`. Il
  redirect del router la accetta come le altre destinazioni della Casa.
- Come Home, Wallet e Profilo usa la stessa pagina del router
  (`SchermataCasa`): così il Wallet resta montato e non perde scheda, filtri e
  scroll mentre si è in Attività.
- Ingresso: la stessa `TransizioneModulo` del Wallet, con l'icona
  `Immagini.calendario` che vola dalla Home; ritorno breve; Back (o la freccia
  in alto) torna alla Home; con "riduci movimento" niente icona.
- La pagina riusa `AttivitaPage` (filtri, ricerca, carosello) e il modulo
  `AttivitaFormPage` esistenti. In alto: freccia "Torna alla Home personale" e
  il titolo "Attività". In basso, al posto della barra del Wallet, solo il +
  (stessa posizione e stesso stile): apre il modulo di una nuova attività.
- La pagina si costruisce la prima volta che si apre Attività e poi resta
  montata, come il Wallet. Riaprendola si rileggono le attività (l'altra
  persona della Casa può averle cambiate); la prima apertura usa i dati già
  caricati all'avvio.

### 2. Il Wallet

- La barra perde la scheda Attività: restano Home (la Dashboard), Spese,
  Storico e il + al centro. Il + resta centrato: a destra c'è solo Storico,
  che occupa lo spazio di due voci.
- Il + del Wallet apre direttamente il modulo di una nuova spesa (prima
  chiedeva "Spesa o Attività?"). Il foglio di scelta non serve più e si toglie
  dal Kit e dal catalogo.
- "Vedi tutte" (attività) nella Dashboard porta a `/attivita` tramite il router.
- Restano come sono, da decidere col PO (vedi in fondo): il carosello delle
  attività nella Dashboard e lo Storico (spese pagate + attività completate).

### 3. Via il ponte

- Si tolgono `RichiestaScheda`, la logica del ponte in `SchermataCasa` e
  `SchermataPrincipale` e i due test del ponte. Al loro posto: "Wallet riapre
  l'ultima scheda visitata" e "Attività apre la sua pagina".

### 4. Controller condivisi (A7, P7)

Wallet (carosello della Dashboard) e Attività usano lo stesso
`AttivitaController`; il modulo di un'attività può aprire una spesa collegata,
che usa lo `SpeseController`. Per condividerli senza passarli di costruttore
in costruttore:

- `speseCasaProvider(homeId)` e `attivitaCasaProvider(homeId)` (in
  `lib/principale/moduli_casa.dart`, che compone i moduli): creano i controller
  della Casa e li chiudono quando nessuna pagina li usa più (`autoDispose`).
  Cambiando sessione o Casa le pagine si ricreano e i controller con loro (P7).
- I controller precaricati dall'avvio si usano una volta sola e solo per la
  stessa sessione e la stessa Casa (`DatiCasaPrecaricati.prendiSpese` /
  `prendiAttivita`).
- Aprire il modulo di un'attività o di una spesa (con il collegamento tra i
  due) è una funzione sola, usata dal Wallet e da Attività.

### 5. Dove sta il codice nuovo (A1, A2)

- `lib/attivita/schermate/modulo_attivita_page.dart`: la pagina della
  destinazione (titolo, `AttivitaPage`, +). Non importa il Wallet né le spese.
- `lib/principale/schermata_attivita.dart`: collega la pagina ai provider e al
  modulo dell'attività (il guscio dell'app conosce entrambi i moduli).
- `PiuGalleggiante` nel Kit (`barra_casa.dart`): il + da solo, con gli stessi
  margini della barra del Wallet, e nel catalogo.
- I file esistenti di `lib/attivita/` non si spostano (A9: task dedicato).
- `AttivitaController` resta un `ChangeNotifier`: la migrazione a `Notifier`
  è facoltativa e la lascio a un task dedicato, per non allargare questo.

## Fuori ambito

- Lo Storico (resta nel Wallet, con spese e attività).
- Spostare i file esistenti di Attività in `dati/`, `logica/`, `schermate/`.
- Togliere la dipendenza già esistente di `attivita_form_page.dart` da
  `spese/` (A2): andrà in `collegamento/` con un task dedicato.

## Test

- Router: `/attivita` è un indirizzo della Casa; Back torna a `/home`.
- Home → Attività: pagina Attività con le attività, senza barra del Wallet,
  icona del calendario durante l'ingresso, ritorno alla Home.
- Wallet riapre l'ultima scheda visitata anche dopo essere passati da Attività.
- "Vedi tutte" porta a `/attivita`.
- Il + di Attività apre "Nuova attività"; il + del Wallet apre "Nuova spesa".
- Precaricamento: la prima apertura di Attività non rilegge, la seconda sì.
- Golden aggiornati di proposito: `vuoto_spese_*` (la barra ha tre voci) e
  `vuoto_attivita_*` (sotto c'è solo il +).

## Da decidere col PO

- **Storico**: oggi è nel Wallet e mostra anche le attività completate. Va
  bene così o le attività completate vanno solo in Attività?
- **Dashboard del Wallet**: mostra ancora il carosello delle attività e apre
  il modulo di un'attività. Resta o si toglie (P5: il Wallet non gestisce
  le attività)?
- **"Vedi tutte" dal Wallet**: porta ad Attività e Back torna alla Home, non al
  Wallet (una sola voce di cronologia per le destinazioni della Casa).
