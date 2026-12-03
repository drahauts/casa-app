# Home personale con orbita dei moduli — specifica breve

Data: 2026-12-03 · Stato: approvata in conversazione dal product owner

## Perché
Casa non è solo il Wallet (P1). La Home deve mostrare la Casa attiva come centro dello spazio condiviso, con i moduli intorno, e tenere separato lo spazio personale (Diario, P4).

## Cosa cambia
- La parte centrale della Home personale (riquadro "Case" e griglia di 4 card) diventa una **composizione a orbita**: la Casa al centro, con sotto il **nome della Casa attiva**; intorno 5 moduli disposti su un'ellisse: Wallet, Attività, Persone, Impostazioni, Archivio (in senso orario dall'alto a sinistra).
- Un'ellisse sottile con puntini luminosi, disegnata nel codice con i colori del tema, collega i moduli.
- Restano come sono: saluto e campanella, selettore "Casa attiva", card del Diario (fuori dall'orbita), barra `Case | Esplora | Home | Avvisi | Profilo`.
- Icone (U4): Casa `casa_house.png`, Wallet `wallet.png`, Attività `calenar.png`, Archivio `archive.png`, Persone `person.png`, Impostazioni `settings.png`, Diario `diary.png`.

## Comportamento dei tocchi
| Tocco | Effetto |
|---|---|
| Wallet | Apre il Wallet con l'animazione di ingresso esistente; la scheda resta quella dell'ultima visita |
| Attività | **Ponte temporaneo:** apre il Wallet sulla scheda Attività, con l'animazione di ingresso e l'icona `calenar.png` |
| Archivio, Persone, Impostazioni, Diario | Snackbar `Funzionalità in arrivo` |
| Casa al centro, selettore "Casa attiva" | Niente; non hanno aspetto da pulsante (niente freccia nel selettore) |

## Approcci considerati
1. **`Stack` con posizioni calcolate (scelto).** Posizioni dei moduli calcolate su un'ellisse; si adatta allo schermo e a un numero variabile di moduli; prepara il futuro movimento fluttuante.
2. Righe e colonne "finte orbita": semplice ma quasi una griglia, rigido.
3. `CustomMultiChildLayout`: stesso risultato della 1, più astratto senza vantaggi qui (A8).

## Vincoli
- Kit UI e token (U1), tema chiaro e scuro (U2), aree di tocco ≥ 48 e testo fino a 1,5× (U5): con testo grande o schermi stretti l'orbita si allunga in altezza invece di sovrapporre gli elementi.
- Icone ferme: il movimento fluttuante è un task futuro.
- Il calcolo delle posizioni è una funzione pura testata con unit test (A3).
- Niente Riverpod né router in questo task (A9): la Home riceve le azioni dall'esterno.
- Il codice della Home va in `lib/principale/schermate/` (A1). Il riordino dei nomi `principale`/`home` (A10) è un task a parte.

## Fuori dallo scope
Pagina "Le mie Case", più Case, separazione vera di Attività dal Wallet, separazione delle impostazioni Casa/account, movimento delle icone.
