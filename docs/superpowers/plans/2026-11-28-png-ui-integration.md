# PNG UI Integration Implementation Plan

**Goal:** Integrare le illustrazioni PNG già presenti nei punti dell’interfaccia che rappresentano, mantenendo fallback per categorie senza asset.

**Approccio:** Registrare solo le immagini necessarie nel manifest Flutter. Usare fiamma, luce, acqua e Wi‑Fi nelle rappresentazioni delle categorie e nei relativi punti di selezione; usare calendario nei due campi scadenza, portafoglio nel riepilogo dashboard e ricevuta nel titolo degli allegati della spesa. Escludere `condominio.png` perché ha lo sfondo a scacchiera incorporato. Non aggiungere dipendenze.

**Ambito:** `pubspec.yaml`, mapping e renderer categoria in `lib/ui/categorie.dart`, `lib/ui/dashboard/riquadro_categoria.dart`, `lib/ui/liste/quadratino_categoria.dart`, filtro in `lib/spese/spese_page.dart`; date in `lib/ui/secondarie/riga_impostazione.dart`, `lib/attivita/attivita_form_page.dart`, `lib/spese/modifica_spesa_page.dart`; riepilogo in `lib/ui/dashboard/card_totale.dart`; allegati in `lib/allegati/sezione_allegati.dart` e chiamata da `lib/spese/modifica_spesa_page.dart`.

**Vincoli:** Usare i file immagine già forniti in `assets/`; lasciare le icone esistenti per categorie senza PNG; preservare label e semantica dei controlli; procedere in piccoli blocchi e fermarsi per la conferma dopo ciascun blocco.

## Passaggi

1. Registrare nel `pubspec.yaml` gli asset fiamma, luce, acqua, Wi‑Fi, calendario, portafoglio e ricevuta.
2. Aggiungere il mapping immagine delle quattro categorie e visualizzarle nei riquadri, quadratini e filtro; mantenere le icone attuali come fallback.
3. Usare il calendario nelle righe scadenza, il portafoglio nel riepilogo e la ricevuta nel titolo allegati della spesa.
4. Controllare i riferimenti asset, le dimensioni e la struttura dei file modificati; non aggiungere o eseguire test in questa fase.
