# Ingresso animato nei moduli

**Goal:** accompagnare Home → Wallet con il PNG 3D, conservando stato e navigazione.
**Architecture:** `TransizioneModulo` nel kit UI mantiene montati origine e
destinazione, con un solo AnimationController. `SchermataCasa` continua a gestire
la LocalHistoryEntry; il Wallet non cambia. Configurazione condivisa per asset,
durata, curve e dimensione; la destinazione è un widget passato al contenitore.
**Tech stack:** API Flutter native, asset esistenti, nessuna dipendenza.
**Spec:** task dell'utente del 30 novembre 2026, esecuzione diretta autorizzata.

## Vincoli

- Restare su `feature/new-home`, preservare modifiche locali, nessun commit/push.
- Nessun AGENTS.md/CLAUDE.md fisico trovato; applicare le istruzioni in chat.
- Apertura 400 ms, feedback 90 ms in parallelo, ritorno 160 ms senza icona.
- Navigazione immediata; nessun timer, attesa di rete o attesa del precaricamento.
- Stato conservato; blocco interazioni durante la transizione e guardia ai tap.
- Con animazioni ridotte, passaggio immediato e nessuna compressione.
- Moduli futuri continuano a mostrare “Funzionalità in arrivo”.

## Approccio

Una route aggiuntiva complicherebbe la cronologia locale e la conservazione del
Wallet. Un overlay separato richiederebbe una seconda gestione del ciclo di vita.
Scelto il contenitore animato condiviso intorno alle schermate già montate:
opacità e scala, con Offstage/TickerMode alle estremità e PNG precaricato alla
stessa risoluzione usata in animazione. Nessun blur aggiunto.

## Attività

- [x] Analizzare regole, branch, navigazione, card e asset.
- [x] Scrivere test comportamentali e verificarne il fallimento.
- [x] Implementare `lib/ui/navigazione/transizione_modulo.dart`, esportarlo dal kit
  e integrarlo in `lib/principale/schermata_casa.dart`.
- [x] Aggiungere feedback opzionale in `CardFunzione`, attivo solo per Wallet.
- [x] Verificare configurazione, temi, animazioni ridotte anche durante l'ingresso,
  tap ripetuti, Back anticipato, stato e dispose durante l'animazione.
- [x] Eseguire flutter analyze, test pertinenti, golden esistenti e suite completa.
- [x] Revisione finale e resoconto dei limiti delle verifiche.

## Review focus

Back durante l'ingresso; modifica delle preferenze di movimento a transizione
in corso; logout/dispose con controller attivo; tap ripetuti anche da callback
già acquisita; nessuna ricreazione delle schermate e nessuna schermata vuota.

## Registro

Le modifiche locali precedenti su app, Profilo, shell, Home e relativi test/golden
sono conservate. Il piano viene eseguito nella checkout richiesta dall'utente.

La revisione indipendente ha segnalato il focus da tastiera ancora attivo nelle
schermate in dissolvenza: riprodotto con test fallito e corretto con ExcludeFocus
durante la transizione e nella schermata nascosta. Gli 11 nuovi test passano.

Per riutilizzare il componente, passare a `TransizioneModulo` la nuova schermata
come `destinazione`, il relativo PNG in `IngressoModulo.immagine` e lo stato
di apertura in `attivo`, aggiornato dalla navigazione esistente. Le due schermate
rimangono montate. Durate, curve e dimensione dell'icona sono configurabili.
Il precaricamento parte dalle dipendenze del widget, alla stessa risoluzione
di `ImmagineIcona`; non viene atteso dal tap. I frame aggiornano soltanto scala
e opacità. Offstage, TickerMode e RepaintBoundary limitano lavoro e ridisegni.

Non sono stati modificati Wallet, dipendenze, asset o baseline golden. Nessun
test con dati reali e nessuna misurazione di frame su dispositivo fisico: la
fluidità percepita e le prestazioni su Android/iOS vanno confermate sul telefono.

## Esito

- `flutter analyze`: nessun problema.
- `flutter test --reporter expanded`: 681 test superati, nessun fallimento,
  inclusi gli 11 nuovi e i golden esistenti senza aggiornamenti.
- `dart format --output=none --set-exit-if-changed` sui sette file Dart della
  task e `git diff --check`: superati.
- Verifica visiva con Wallet reale e repository finti: fotogrammi a 100, 200
  e 400 ms nei due temi, salvati soltanto nella directory ignorata `build/`.
- La suite conserva gli avvisi di hit-test preesistenti nei test del carosello
  attività con testo ingrandito; nessun errore residuo introdotto.
- Branch `feature/new-home`; nessun commit, push o modifica a main.

## Pubblicazione autorizzata

Con la richiesta successiva l'utente ha autorizzato il commit di tutte le
modifiche locali, il push, la PR e il merge verso `develop`, seguiti dalla build
IPA tramite il workflow iOS esistente. Questa autorizzazione sostituisce il
precedente vincolo di lasciare le modifiche senza commit. `main` resta escluso.
