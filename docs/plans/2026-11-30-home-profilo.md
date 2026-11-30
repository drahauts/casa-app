# Home 3D e Profilo — piano di implementazione

**Obiettivo:** rifinire la Home esistente e rendere il Profilo una destinazione
della navigazione principale, senza modificare le funzionalità del Wallet.

**Architettura:** conservare `SchermataCasa`, il suo `IndexedStack` e la cronologia
locale già usata dal Wallet. Aggiungere il Profilo alla stessa cronologia e
riutilizzare `ImpostazioniPage` con il medesimo `OnboardingController`.
La barra personale compare una sola volta nella destinazione visibile.

**Tecnologie:** Flutter, Dart, kit UI e test widget/golden esistenti.

**Specifica:** task Casa Flutter fornita il 30 novembre 2026. L'ultima richiesta
autorizza esecuzione autonoma, commit e push su `feature/new-home` e prevale
sul divieto di commit/push dell'allegato. Non cambiare branch o intervenire su main.

## Vincoli e scelte

- Conservare testi, temi, due colonne, aree di tocco e dimensioni delle card.
- Centralizzare le misure Home nei token: Casa 144, funzioni 72, Diario 48.
  Le prime due misure si riferiscono al PNG prima della compensazione dei margini.
- Il PNG Persone contiene tutte le teste. Il ritaglio dipende dai vincoli
  applicati prima del calcolo della sagoma: isolare il riquadro originale con
  `FittedBox(fit: BoxFit.scaleDown)` e mantenere `BoxFit.contain` sull'immagine.
- Registrare e usare `assets/icon/diary.png` esistente, senza alterarlo.
- Profilo riutilizza dati, avatar, invito e logout della schermata esistente.
- Rimuovere solo l'accesso Impostazioni del Wallet; la card Home resta in arrivo.

## Passi e verifiche

- [x] Scrivere test per Profilo, selezione della barra, Home/indietro, logout,
  rimozione del pulsante Wallet e immagine Persone sotto vincoli bassi.
- [x] Eseguire i nuovi test e verificare i fallimenti attesi.
- [x] Integrare Profilo nella navigazione principale e rimuovere il vecchio accesso.
- [x] Ridurre le illustrazioni, correggere i vincoli e integrare il Diario.
- [x] Eseguire i test pertinenti e aggiornare/ispezionare i golden chiaro/scuro.
- [x] Eseguire `flutter analyze`, l'intera suite e una revisione finale.

Chiusura: commit mirato e push su `origin/feature/new-home`; l'esito remoto
viene verificato e riportato nel resoconto finale della task.

## Punti della revisione

- Indietro dal Profilo e Home dalla barra ripristinano Home e selezione corretta.
- Logout dal Profilo elimina cronologia e stato dell'account precedente.
- Wallet conserva filtri, scheda e controller dopo la visita al Profilo.
- Persone resta intera a 320 px; nessun overflow con testo 1,5× o safe area.
- Invito, copia e logout restano accessibili sopra la barra principale.

## Verifiche eseguite

- Baseline: 59 test pertinenti superati prima delle modifiche.
- Regressione riprodotta: il PNG Persone diventava 84×56 anziché quadrato;
  il test passa dopo la correzione dei vincoli.
- Test nuovi: Profilo, selezione semantica, ritorno Home/indietro, copia invito,
  logout/nuovo accesso e stato Wallet. Home provata a 320/390/480 px, Profilo
  a 320×568 px, entrambi in chiaro/scuro con testo 1,5× e safe area.
- Golden Home aggiornati e nuovi golden Profilo compatto ispezionati visivamente.
- Aggiornati i quattro test d'integrazione che usavano il vecchio ingresso Wallet.
- Revisione indipendente del diff: nessun rilievo concreto.
- `flutter analyze`: nessun problema.
- `flutter test`: tutti i 662 test superati, inclusi i golden degli stati vuoti
  condivisi, senza aggiornarne le immagini di riferimento.
