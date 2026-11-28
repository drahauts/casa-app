# Audit dell’iconografia

**Progetto:** Casa (Flutter/Dart)  
**Data:** 28 novembre 2026  
**Perimetro:** schermate e componenti in `lib/`, dipendenze Flutter, asset applicativi e icone di avvio web/iOS/Android. Le bozze di design e i test non sono conteggiati come UI runtime.  
**Modalità:** analisi in sola lettura; il presente documento è l’unico artefatto prodotto.

## 1. Riepilogo

- **Libreria effettivamente usata:** `Icons` di Flutter Material (Material Icons, stile per lo più `*_rounded`), abilitata da `uses-material-design: true` in [pubspec.yaml](pubspec.yaml:58).
- **Librerie dichiarate ma non usate dal codice dell’app:** `cupertino_icons` è presente in [pubspec.yaml](pubspec.yaml:34), ma non risultano riferimenti a `CupertinoIcons`. Non risultano Font Awesome, Material Symbols come dipendenza separata, né altri pacchetti d’icone.
- **Icone custom SVG:** nessuna occorrenza di `.svg`, `SvgPicture` o widget SVG in `lib/` e `assets/`.
- **Emoji nel testo UI:** 👋, 🎉, ✅ (3 caratteri distinti e 3 occorrenze runtime). Un’altra 👋 appare solo in un commento e non viene visualizzata.
- **CSS, pseudo-elementi e background CSS:** non applicabili alle schermate, che sono costruite con widget Flutter. Nessuna icona CSS rilevata. Il codice disegna sfondi e bordi decorativi con widget e `CustomPainter`, non pittogrammi.
- **Icone d’avvio:** sono presenti immagini raster per launcher/PWA, descritte nella sezione 3; non sono pittogrammi inline dell’interfaccia e restano escluse dai totali runtime.
- **Totali dichiarativi UI:** **36 identificativi visivi distinti** (33 icone Material + 3 emoji) e **53 occorrenze statiche runtime** (50 riferimenti a nomi `Icons.*` + 3 emoji). Questi numeri contano i punti nel sorgente, non il numero di volte che una lista o un widget può apparire a runtime. Gli asset launcher e gli elementi Material creati automaticamente dai widget framework sono conteggi separati.

### Metodo di conteggio

Un’occorrenza è un riferimento `Icons.nome` nel Dart oppure un emoji inserito in testo runtime. Una stessa icona riutilizzata in file diversi è una sola icona distinta, con più occorrenze. I riferimenti a `categoria.icona`, `filtro.icona`, `scheda.icona` e `IconData icona` sono punti di visualizzazione dinamici già alimentati dai mapping Material conteggiati; non introducono nuovi identificativi statici. Le righe di catalogo demo sono incluse perché fanno parte del codice UI dell’app.

## 2. Inventario completo

Le descrizioni accessibili indicate sotto riguardano il contesto che dà significato all’icona: per lo più testo accanto, testo del pulsante, tooltip o `Semantics`. Le singole icone Material sono generalmente decorative e non ricevono una label propria.

### Navigazione

| Nome | Anteprima | Categoria | Utilizzo | Componente | Posizione (file:riga) | Tipologia | Dinamica | Accessibilità | Occorrenze |
|---|---|---|---|---|---|---|---|---|---:|
| home_rounded | Material: home | Navigazione / casa | Scheda Home; categoria Affitto; riepilogo casa nelle Impostazioni; demo catalogo | `BarraCasa`, `QuadratinoCategoria`/`RiquadroCategoria`, `ImpostazioniPage`, catalogo | [barra_casa.dart](lib/ui/navigazione/barra_casa.dart:11); [categorie.dart](lib/ui/categorie.dart:8); [impostazioni_page.dart](lib/impostazioni/impostazioni_page.dart:79); [catalogo_page.dart](lib/ui/catalogo/catalogo_page.dart:427) | Icon Library | Mappata da enum / demo | La scheda ha label semantica “Home”; nei riquadri il testo “Affitto”; Impostazioni ha testo casa. | 4 |
| euro_rounded | Material: € | Navigazione / pagamenti | Scheda Spese, azione “Aggiungi spesa”, stato lista vuota, demo | `BarraCasa`, `FoglioScelta`, `StatoVuoto`, catalogo, `SpesePage` | [barra_casa.dart](lib/ui/navigazione/barra_casa.dart:12); [foglio_scelta.dart](lib/ui/navigazione/foglio_scelta.dart:42); [spese_page.dart](lib/spese/spese_page.dart:119); [catalogo_page.dart](lib/ui/catalogo/catalogo_page.dart:186) | Icon Library | Stati vuoti e foglio; demo | Label della scheda o testo “Spesa”; nello stato vuoto è accompagnata dalla frase e azione. | 4 |
| task_alt_rounded | Material: attività completata | Navigazione / attività | Scheda Attività, scelta “Attività”, stato vuoto “In arrivo”, demo | `BarraCasa`, `FoglioScelta`, `DashboardPage`, `AttivitaPage` | [barra_casa.dart](lib/ui/navigazione/barra_casa.dart:13); [foglio_scelta.dart](lib/ui/navigazione/foglio_scelta.dart:50); [dashboard_page.dart](lib/dashboard/dashboard_page.dart:75); [dashboard_page.dart](lib/dashboard/dashboard_page.dart:92); [attivita_page.dart](lib/attivita/attivita_page.dart:41) | Icon Library | Stato e navigazione | Le schede e gli stati hanno label testuali; nei fogli c’è il testo “Attività”. | 5 |
| history_rounded | Material: cronologia | Navigazione / storico | Scheda Storico della barra principale | `BarraCasa` | [barra_casa.dart](lib/ui/navigazione/barra_casa.dart:14) | Icon Library | Statica | La scheda espone la label “Storico” via `Semantics`. | 1 |
| add_rounded | Material: + | Azioni UI / allegati | Pulsante centrale “Aggiungi” e pulsante aggiungi allegato | `PulsantePiu`, `PulsanteAggiungiAllegato` | [barra_casa.dart](lib/ui/navigazione/barra_casa.dart:208); [allegati.dart](lib/ui/moduli/allegati.dart:104) | Icon Library | Statica | Pulsante centrale: `Tooltip('Aggiungi')`; allegato: `Semantics` e testo “Aggiungi”. | 2 |
| arrow_back_rounded | Material: freccia indietro | Navigazione / controllo | Ritorno dalle schermate secondarie | `IntestazioneCasa` tramite `PulsanteCerchio` | [intestazione_casa.dart](lib/ui/secondarie/intestazione_casa.dart:29); label e tooltip del wrapper in [pulsanti.dart](lib/ui/base/pulsanti.dart:58) | Icon Library | Statica | Etichetta fornita dal chiamante al pulsante circolare e mostrata come tooltip. | 1 |
| chevron_right_rounded | Material: chevron | Navigazione / affordance | Link a sezione, righe impostazioni e collegamento; tre istanze | `IntestazioneSezione`, `Collegamento`, `RigaImpostazione` | [intestazione_sezione.dart](lib/ui/dashboard/intestazione_sezione.dart:29); [collegamento.dart](lib/ui/moduli/collegamento.dart:35); [riga_impostazione.dart](lib/ui/secondarie/riga_impostazione.dart:50) | Icon Library | Statica | In genere accanto a testo descrittivo; decorativa. | 3 |

### Categorie di spesa, casa e utenze

Le otto associazioni qui sotto sono centralizzate nell’estensione `AspettoCategoria`, in [categorie.dart](lib/ui/categorie.dart:7). Sono usate dinamicamente dai riquadri dashboard, dai quadratini nelle righe e dai filtri/selettori. I colori sono mappati separatamente per tema nello stesso file. La colonna occorrenze indica il riferimento dichiarativo nel mapping; non il numero variabile di widget disegnati.

| Nome | Anteprima | Categoria | Utilizzo | Componente | Posizione (file:riga) | Tipologia | Dinamica | Accessibilità | Occorrenze |
|---|---|---|---|---|---|---|---|---|---:|
| apartment_rounded | Material: edificio | Casa / condominio | Categoria Condominio | `AspettoCategoria` → `RiquadroCategoria` / `QuadratinoCategoria` | [categorie.dart](lib/ui/categorie.dart:9); renderer [riquadro_categoria.dart](lib/ui/dashboard/riquadro_categoria.dart:58), [quadratino_categoria.dart](lib/ui/liste/quadratino_categoria.dart:34) | Icon Library | Selezionata dal valore categoria | L’etichetta categoria è esposta tramite testo e `Semantics`. | 1 |
| build_rounded | Material: attrezzi | Casa / manutenzione | Categoria Manutenzione | `AspettoCategoria` → renderer categoria | [categorie.dart](lib/ui/categorie.dart:14); [riquadro_categoria.dart](lib/ui/dashboard/riquadro_categoria.dart:58) | Icon Library | Da enum categoria | Nome categoria testuale; pittogramma decorativo. | 1 |
| category_rounded | Material: categorie | Altre categorie di spesa | Categoria Altro | `AspettoCategoria` → renderer categoria | [categorie.dart](lib/ui/categorie.dart:15); [riquadro_categoria.dart](lib/ui/dashboard/riquadro_categoria.dart:58) | Icon Library | Da enum categoria | Nome categoria testuale. | 1 |
| lightbulb_rounded | Material: lampadina | Utenze / elettricità | Categoria Luce | `AspettoCategoria` → renderer categoria | [categorie.dart](lib/ui/categorie.dart:10); [riquadro_categoria.dart](lib/ui/dashboard/riquadro_categoria.dart:58) | Icon Library | Da enum categoria | Nome categoria testuale. | 1 |
| local_fire_department_rounded | Material: fiamma | Utenze / gas | Categoria Gas | `AspettoCategoria` → renderer categoria | [categorie.dart](lib/ui/categorie.dart:11); [riquadro_categoria.dart](lib/ui/dashboard/riquadro_categoria.dart:58) | Icon Library | Da enum categoria | Nome categoria testuale. | 1 |
| water_drop_rounded | Material: goccia | Utenze / acqua | Categoria Acqua | `AspettoCategoria` → renderer categoria | [categorie.dart](lib/ui/categorie.dart:12); [riquadro_categoria.dart](lib/ui/dashboard/riquadro_categoria.dart:58) | Icon Library | Da enum categoria | Nome categoria testuale. | 1 |
| wifi_rounded | Material: Wi‑Fi | Utenze / internet | Categoria Internet | `AspettoCategoria` → renderer categoria | [categorie.dart](lib/ui/categorie.dart:13); [riquadro_categoria.dart](lib/ui/dashboard/riquadro_categoria.dart:58) | Icon Library | Da enum categoria | Nome categoria testuale. | 1 |

### Attività, scadenze, pagamenti e stati

| Nome | Anteprima | Categoria | Utilizzo | Componente | Posizione (file:riga) | Tipologia | Dinamica | Accessibilità | Occorrenze |
|---|---|---|---|---|---|---|---|---|---:|
| calendar_month_rounded | Material: calendario | Scadenze / calendario | Apertura selettore data nel modulo attività | `AttivitaFormPage` | [attivita_form_page.dart](lib/attivita/attivita_form_page.dart:161) | Icon Library | Statica | È dentro `IconButton` con label testuale della data; verificare label/tooltip specifica del controllo nel contesto. | 1 |
| event_rounded | Material: evento | Scadenze / calendario | Campo scadenza della spesa | `ModificaSpesaPage` tramite campo data | [modifica_spesa_page.dart](lib/spese/modifica_spesa_page.dart:251) | Icon Library | Statica | Il campo è accompagnato dall’etichetta “Scadenza”. | 1 |
| check_rounded | Material: spunta | Attività / selezione | Segna attività come fatta; indica selezione categoria | `RigaAttivita`, `_Pastiglia` | [riga_attivita.dart](lib/ui/liste/riga_attivita.dart:84); [selettore_categoria.dart](lib/ui/moduli/selettore_categoria.dart:83) | Icon Library | Condizionale sullo stato/selezione | `RigaAttivita` ha semantica “Segna come fatta: …”; selettore espone label e stato selezionato. | 2 |
| check_circle_rounded | Material: spunta in cerchio | Pagamenti / stato | Indicatore della spesa pagata | `RigaSpesa` | [riga_spesa.dart](lib/ui/liste/riga_spesa.dart:60) | Icon Library | Condizionale sullo stato | Accanto al testo “Pagata”; icona di stato. | 1 |
| check_circle_outline_rounded | Material: cerchio/spunta contorno | Pagamenti / azione | “Segna come pagata” | `ModificaSpesaPage` | [modifica_spesa_page.dart](lib/spese/modifica_spesa_page.dart:300) | Icon Library | Statica | Pulsante include etichetta testuale. | 1 |
| wifi_off_rounded | Material: Wi‑Fi assente | Stati / rete | Banner “Nessuna connessione” | `BannerConnessione` | [stati.dart](lib/ui/base/stati.dart:97) | Icon Library | Mostrata in assenza rete | Banner `Semantics(liveRegion: true)` contiene la descrizione testuale. | 1 |

### Azioni, impostazioni, allegati e altri controlli

| Nome | Anteprima | Categoria | Utilizzo | Componente | Posizione (file:riga) | Tipologia | Dinamica | Accessibilità | Occorrenze |
|---|---|---|---|---|---|---|---|---|---:|
| copy_rounded | Material: copia | Azioni UI / impostazioni | Copia codice invito | `CardCodiceInvito` | [card_codice_invito.dart](lib/ui/secondarie/card_codice_invito.dart:57) | Icon Library | Statica | Pulsante con label “Copia”. | 1 |
| delete_rounded | Material: cestino | Azioni UI / eliminazione | Rimuove allegato; elimina attività | `SezioneAllegati`, `AttivitaFormPage` | [sezione_allegati.dart](lib/allegati/sezione_allegati.dart:66); [attivita_form_page.dart](lib/attivita/attivita_form_page.dart:182) | Icon Library | Azione contestuale | L’azione è nominata dal testo (“Elimina” / “Elimina attività”). | 2 |
| delete_outline_rounded | Material: cestino contorno | Azioni UI / eliminazione | Elimina spesa in modifica | `ModificaSpesaPage` | [modifica_spesa_page.dart](lib/spese/modifica_spesa_page.dart:213) | Icon Library | Visibile solo in modifica | `IconButton` ha tooltip “Elimina”. | 1 |
| face_rounded | Material: volto | Onboarding / demo | Icona di esempio nel catalogo | Catalogo componenti | [catalogo_page.dart](lib/ui/catalogo/catalogo_page.dart:419) | Icon Library | Statica, solo demo | È una demo; il testo circostante descrive il campione. | 1 |
| link_rounded | Material: collegamento | Altre funzionalità / collegamento | Accesso a elemento collegato | `Collegamento` | [collegamento.dart](lib/ui/moduli/collegamento.dart:30) | Icon Library | Statica | Titolo testuale associato. | 1 |
| logout_rounded | Material: uscita | Impostazioni / account | Esci dalla casa/account | `ImpostazioniPage` | [impostazioni_page.dart](lib/impostazioni/impostazioni_page.dart:96) | Icon Library | Statica | Pulsante etichettato “Esci”. | 1 |
| open_in_new_rounded | Material: apri esterno | Allegati / azioni | Apre allegato | `SezioneAllegati` | [sezione_allegati.dart](lib/allegati/sezione_allegati.dart:61) | Icon Library | Azione contestuale | Voce menu con testo “Apri”. | 1 |
| photo_camera_rounded | Material: fotocamera | Allegati / acquisizione | Scegli acquisizione da fotocamera | `SceltaFonte` | [scelta_fonte.dart](lib/allegati/scelta_fonte.dart:28) | Icon Library | Statica | Voce menu testuale. | 1 |
| photo_library_rounded | Material: galleria | Onboarding / allegati | Sceglie una foto profilo o da galleria | `PhotoScreen`, `SceltaFonte` | [scelta_fonte.dart](lib/allegati/scelta_fonte.dart:33); [photo_screen.dart](lib/onboarding/photo_screen.dart:81) | Icon Library | Stato bottone foto | Pulsanti hanno label “Scegli una foto”/“Cambia foto” o voce “Galleria”. | 2 |
| picture_as_pdf_rounded | Material: PDF | Allegati | Selezione fonte PDF e anteprima di allegato PDF | `SceltaFonte`, `AnteprimaAllegato` | [scelta_fonte.dart](lib/allegati/scelta_fonte.dart:38); [allegati.dart](lib/ui/moduli/allegati.dart:55) | Icon Library | L’anteprima dipende dal tipo file | Nome file associato; semantica `nomeFile`. | 2 |
| refresh_rounded | Material: aggiorna | Azioni UI / codice invito | Rigenera codice invito | `CardCodiceInvito` | [card_codice_invito.dart](lib/ui/secondarie/card_codice_invito.dart:63) | Icon Library | Statica | Pulsante con label “Rigenera”. | 1 |
| search_rounded | Material: lente | Catalogo / ricerca | Esempio barra di ricerca nel catalogo UI | Catalogo componenti | [catalogo_page.dart](lib/ui/catalogo/catalogo_page.dart:391) | Icon Library | Statica, demo | La hint di ricerca descrive il controllo. | 1 |
| settings_rounded | Material: ingranaggio | Impostazioni | Accesso impostazioni dalla Dashboard | `Saluto` tramite `PulsanteCerchio` | [saluto.dart](lib/ui/dashboard/saluto.dart:31); wrapper accessibile [pulsanti.dart](lib/ui/base/pulsanti.dart:58) | Icon Library | Statica | Label/tooltip sono passati al wrapper del pulsante. | 1 |

### Emoji

| Nome | Anteprima | Categoria | Utilizzo | Componente | Posizione | Tipologia | Dinamica | Accessibilità | Occorrenze |
|---|---|---|---|---|---|---|---|---|---:|
| Saluto | 👋 | Dashboard / saluto | Aggiunto dopo il nome della persona | `Saluto` | [saluto.dart](lib/ui/dashboard/saluto.dart:25) | Emoji Unicode nel testo | Il nome è dinamico; l’emoji è fissa | Letta come parte del testo del nome; non è separata da una semantica dedicata. | 1 |
| Tutto pagato | 🎉 | Pagamenti / feedback | Decorazione del chip “Tutto pagato” | `CardTotale` | [card_totale.dart](lib/ui/dashboard/card_totale.dart:62) | Emoji Unicode nel testo | Condizionale: appare quando non ci sono spese | Il testo “Tutto pagato” comunica lo stato; emoji non separata. | 1 |
| Configurazione Supabase | ✅ | Stato / feedback tecnico | Conferma della configurazione nella schermata diagnostica iniziale | `_StatoConfigurazione` | [app.dart](lib/app.dart:138) | Emoji Unicode nel testo | Condizionale allo stato configurato | È nel medesimo testo “Supabase configurato”; nessuna descrizione separata. | 1 |

### Immagini e rappresentazioni raster

| Nome | Anteprima / riferimento | Categoria | Utilizzo | Componente | Posizione | Tipologia | Dinamica | Accessibilità | Occorrenze individuate |
|---|---|---|---|---|---|---|---|---|---:|
| Avatar persona | Foto oppure iniziale su gradiente | Profilo / onboarding / impostazioni | Immagine profilo; fallback iniziale; avatar da 36 o 72 px | `AvatarCasa` | [avatar_casa.dart](lib/ui/base/avatar_casa.dart:8); usi in [photo_screen.dart](lib/onboarding/photo_screen.dart:75), [impostazioni_page.dart](lib/impostazioni/impostazioni_page.dart:118) | Foto via `ImageProvider` o iniziale tipografica; gradiente Flutter | Dinamica: foto utente, fallback iniziale derivata dal nome | `Semantics(label: 'Foto di $nome', image: true)`; contenuto figlio escluso dalla semantica. | 1 implementazione condivisa; 3 punti d’uso individuati |
| Miniatura allegato | Foto selezionata | Allegati / attività / spese | Anteprima quadrata 72×72 di un’immagine allegata | `AnteprimaAllegato` | [allegati.dart](lib/ui/moduli/allegati.dart:40) | Immagine raster via `DecorationImage` | Dinamica in base alla miniatura allegato | `Semantics(label: nomeFile)` sul controllo; il file fornisce il nome, non una descrizione visiva dell’immagine. | 1 renderer condiviso |
| Foto allegato a schermo intero | Foto da URL | Allegati | Visualizza la foto selezionata | `VisoreFoto` | [visore_foto.dart](lib/allegati/visore_foto.dart:24) | `Image.network` | Dinamica da URL | In `Image.network` non si vede un `semanticLabel`; verificare se la foto è informativa o solo contenuto già nominato nel contesto. | 1 renderer |
| Icona app web | `web/icons/Icon-192.png`, `Icon-512.png`, varianti maskable | Avvio app / PWA | Icona installazione web e touch icon | PWA manifest / meta Apple | [manifest.json](web/manifest.json:11); [index.html](web/index.html:27) | Raster PNG | Statica | Le icone launcher non hanno label runtime; nomi e ruolo arrivano da manifest/browser. Sono 4 file. | 4 file |
| Icona launcher Android | `ic_launcher.png` nelle densità mipmap | Avvio app Android | Icona launcher nativa | Configurazione Android | [AndroidManifest.xml](android/app/src/main/AndroidManifest.xml:7); file `android/app/src/main/res/mipmap-*/ic_launcher.png` | Raster PNG | Statica, varianti densità | Gestita dal sistema operativo. Sono 5 file. | 5 file |
| Icona app iOS | `Icon-App-*.png` | Avvio app iOS | Icone app nelle dimensioni richieste da iOS | Asset catalog iOS | `ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json` e PNG associati | Raster PNG | Statica, varianti dimensione | Gestita dal sistema operativo. Sono 15 file PNG. | 15 file |

## 3. Componenti, mapping e icone dinamiche

- **Mapping categorie centralizzato:** `AspettoCategoria.icona` associa gli 8 valori `CategoriaSpesa` alle icone in [categorie.dart](lib/ui/categorie.dart:7). Colori, gradiente e colore dell’icona per tema sono nello stesso file. Rendering condiviso in [riquadro_categoria.dart](lib/ui/dashboard/riquadro_categoria.dart:58) e [quadratino_categoria.dart](lib/ui/liste/quadratino_categoria.dart:14); il selettore mostra una spunta condizionale in [selettore_categoria.dart](lib/ui/moduli/selettore_categoria.dart:51).
- **Mapping navigazione:** enum `SchedaCasa` lega quattro etichette alle icone in [barra_casa.dart](lib/ui/navigazione/barra_casa.dart:10). È un secondo mapping applicativo, non un registry generale.
- **Componenti di visualizzazione riusabili:** `BarraCasa`, `PulsantePiu`, `PulsanteCerchio`, `StatoVuoto`, `BannerConnessione`, `QuadratinoCategoria`, `RiquadroCategoria`, `RigaSpesa`, `RigaAttivita`, `SelettoreCategoria`, `AnteprimaAllegato`, `PulsanteAggiungiAllegato`, `AvatarCasa`, `RigaImpostazione` e `FoglioScelta`. Il barrel export del kit è [kit.dart](lib/ui/kit.dart:1).
- **IconData passati come parametri:** `StatoVuoto`, `PulsanteCerchio`, `RigaImpostazione`, `FoglioScelta`, `SceltaFonte` accettano `IconData`; il simbolo visualizzato dipende dal chiamante. Questi non sono registry centralizzati.
- **Generazione dinamica da dati:** le categorie selezionano icona e colore per enum; il filtro spese mostra l’icona della categoria scelta; l’avatar mostra una foto o l’iniziale del nome; l’anteprima allegati mostra miniatura o PDF; la spunta attività/categoria e gli stati successo/rete sono condizionali. Le raccolte possono moltiplicare le istanze a runtime.
- **Elementi grafici custom non-icona:** `SfondoCasa` disegna bagliori radiali; il pulsante “+” ha gradiente e alone; i riquadri categoria usano fondi gradiente; `PulsanteAggiungiAllegato` disegna bordo tratteggiato con `CustomPainter` in [allegati.dart](lib/ui/moduli/allegati.dart:123). Non sono glifi o pittogrammi aggiuntivi.
- **Icone implicite del framework:** componenti Material possono aggiungere controlli propri (ad esempio menu, selettori data, chip eliminabili, segmenti selezionati) senza un `Icons.*` nel codice applicativo. Il loro disegno è fornito da Flutter/Material in base al widget e alla versione SDK; non è contato nei 50 riferimenti espliciti. Il catalogo mostra il selettore data e i controlli UI in [catalogo_page.dart](lib/ui/catalogo/catalogo_page.dart:318).

## 4. Classificazione funzionale

| Categoria richiesta | Risultato osservato |
|---|---|
| Navigazione | `home_rounded`, `euro_rounded`, `task_alt_rounded`, `history_rounded`, `add_rounded`, `arrow_back_rounded`, `chevron_right_rounded`. |
| Dashboard | `settings_rounded`, icone dinamiche categorie, emoji 👋 e 🎉; stato vuoto `task_alt_rounded`; chip e avatar. |
| Categorie di spesa | 8 icone mappate: casa, condominio, luce, gas, acqua, internet, manutenzione, altro. |
| Casa e abitazione | `home_rounded`, `apartment_rounded`, `build_rounded`; avatar persona. |
| Utenze e bollette | `lightbulb_rounded`, `local_fire_department_rounded`, `water_drop_rounded`, `wifi_rounded`; `euro_rounded` per le spese. |
| Pagamenti e finanza | `euro_rounded`, `check_circle_rounded`, `check_circle_outline_rounded`; emoji 🎉 e testi stato. |
| Scadenze e calendario | `calendar_month_rounded`, `event_rounded`. |
| Analisi e statistiche | Nessuna icona specifica rilevata nel codice UI esaminato. |
| Attività e storico | `task_alt_rounded`, `check_rounded`, `history_rounded`. |
| Notifiche | Nessuna icona di notifica o centro notifiche rilevata. Il banner rete usa `wifi_off_rounded`. |
| Impostazioni | `settings_rounded`, `logout_rounded`, `home_rounded`, `chevron_right_rounded`, `copy_rounded`, `refresh_rounded`. |
| Azioni e controlli UI | `add_rounded`, `arrow_back_rounded`, `chevron_right_rounded`, `check_rounded`, `copy_rounded`, `delete_rounded`, `delete_outline_rounded`, `open_in_new_rounded`, `photo_camera_rounded`, `photo_library_rounded`, `picture_as_pdf_rounded`, `refresh_rounded`, `search_rounded`, `link_rounded`. |
| Stati e feedback | `check_rounded`, `check_circle_rounded`, `check_circle_outline_rounded`, `task_alt_rounded`, `wifi_off_rounded`, emoji ✅ e 🎉. |
| Altre funzionalità | Foto/avatar, allegati, onboarding, demo del catalogo e stato configurazione. |

## 5. Analisi del design system

### Palette e temi

L’app definisce i temi chiaro e scuro in [colori.dart](lib/ui/colori.dart:84) e [tema.dart](lib/ui/tema.dart:7), selezionati con `ThemeMode.system` in [app.dart](lib/app.dart:39). La palette principale è viola/lilla e azzurro: nel tema scuro sfondo `#0A0A14`, testo `#F4F4F5`, testo secondario `#BEBEC6`, primario `#C4B5FD`, primario pieno `#7C3AED`; nel chiaro sfondo `#F6F4FC`, testo `#18181B`, secondario `#52525B`, primario `#6D28D9`. Colori successo, errore e categoria hanno token dedicati. Il colore base delle icone è `c.testo` via `iconTheme`; le categorie hanno un colore specifico per ciascun tema; icone decorative contestuali usano spesso `testoSecondario` o `primario`.

### Dimensioni

Le dimensioni esplicite rilevate per icone Material sono **14, 16, 18, 22, 28, 32 e 48 logical px**. La dimensione predefinita Flutter è applicata dove non è indicato `size` (normalmente 24 logical px tramite `IconTheme`). Il pittogramma categoria è `dimensione × 0,55`: 22 px nel quadratino dashboard da 40 e 17,6 px nel quadratino da 32. L’anteprima allegato e gli avatar sono contenitori da 72 px; non corrispondono alla dimensione del glifo. Riferimenti: [tokens.dart](lib/ui/tokens.dart:47), [riquadro_categoria.dart](lib/ui/dashboard/riquadro_categoria.dart:58), [quadratino_categoria.dart](lib/ui/liste/quadratino_categoria.dart:34), [stati.dart](lib/ui/base/stati.dart:31).

### Raggi e linguaggio visivo

Il linguaggio dichiarato è Material 3 arrotondato su superfici vetro/bento. Le icone sono principalmente varianti Material `rounded`. Raggi nominati: 10 px piccolo, 16 medio, 20 grande, 24 extra, 7 casella e 999 pillola in [tokens.dart](lib/ui/tokens.dart:10). Le icone categoria siedono in quadratini arrotondati; il + ha contenitore circolare con gradiente. Le superfici traslucide e i gradienti creano contrasto variabile rispetto al singolo sfondo.

### Contrasto e colore

Il tema fornisce colori distinti per le icone categoria in light/dark e usa colori semantici per successo/errore. Tuttavia non esiste una regola centralizzata di contrasto specifica per i glifi; alcune icone sono impostate con `testoSecondario`, icone categorie usano testo bianco su riquadri scuri colorati e tonalità 700 su fondi pastello nel chiaro. È presente una suite di test UI sul contrasto (`test/ui/contrasto_test.dart`), ma questo audit non ha eseguito test e non dichiara un esito WCAG per ogni coppia colore/sfondo. La spec del kit indica AA come obiettivo in `docs/specs/2026-11-27-kit-ui-design.md` §3.

### Convenzioni di naming

Le icone Material sono nominate con i nomi API Flutter, quasi sempre suffisso `_rounded`. Le proprietà e i componenti applicativi usano nomi italiani (`icona`, `AspettoCategoria`, `PulsanteCerchio`). C’è un mapping coerente per categoria e uno per la navigazione, ma nessun registry globale che indichi nome semantico stabile, categoria, asset/versione, dimensione o comportamento accessibile.

## 6. Duplicazioni e incoerenze

- `home_rounded`, `euro_rounded` e `task_alt_rounded` si riusano in più contesti; la duplicazione è funzionale (navigazione, azioni, categorie o stati), ma il significato dell’icona varia con il testo circostante.
- `delete_rounded` e `delete_outline_rounded` rappresentano la stessa azione con due pesi visivi diversi: eliminazione allegato/attività usa la versione piena, eliminazione spesa quella outline.
- Le icone di categoria sono uniformemente arrotondate e centralizzate; altri widget ricevono icone via parametri, perciò la convenzione `_rounded` non è verificabile dal tipo `IconData` in sé.
- Le emoji introducono un secondo linguaggio stilistico e un rendering dipendente dal sistema operativo/font, a differenza dei glifi Material vettoriali. Sono poche e impiegate nel testo, non come bottoni autonomi.
- `CupertinoIcons` è una dipendenza dichiarata ma non usata: non emerge un mix attuale tra glifi Material e Cupertino.
- Il catalogo UI include icone dimostrative (`face_rounded`, `search_rounded`, `home_rounded`, `euro_rounded`) e può gonfiare il conteggio rispetto alle schermate ordinarie; sono comunque codice UI presente.
- Non sono state verificate visivamente le immagini launcher, quindi non si afferma che lo stile di tali asset sia coerente/incoerente con i pittogrammi inline. Il `manifest.json` conserva i colori starter Flutter `#0175C2` per `theme_color` e `background_color`, distinti dalla palette viola/azzurra di `CasaColori`.

## 7. Accessibilità: stato e problemi da considerare

### Pratiche già presenti

- Barra tab con `SemanticsRole.tabBar`, singoli tab con label italiana, stato `selected` e azione tap in [barra_casa.dart](lib/ui/navigazione/barra_casa.dart:69).
- Pulsanti solo icona con tooltip passato al wrapper `PulsanteCerchio` in [pulsanti.dart](lib/ui/base/pulsanti.dart:46); pulsante + con tooltip “Aggiungi” in [barra_casa.dart](lib/ui/navigazione/barra_casa.dart:190).
- Categoria e selettore forniscono label basata sul nome categoria e rimuovono la semantica ridondante dei glifi in [quadratino_categoria.dart](lib/ui/liste/quadratino_categoria.dart:23) e [selettore_categoria.dart](lib/ui/moduli/selettore_categoria.dart:51).
- Stato di rete segnalato come `liveRegion` e accompagnato da testo in [stati.dart](lib/ui/base/stati.dart:86).
- Avatar ha descrizione `Foto di $nome`; anteprima allegato usa il nome del file; spunta attività ha label d’azione.
- Le icone dentro pulsanti Material con label testuale o voci menu con titolo possono beneficiare della semantica del controllo contenitore.

### Rilievi

- Le icone di stato vuoto sono accanto a una frase, ma non sono esplicitamente escluse dalla semantica né etichettate singolarmente. Un lettore schermo potrebbe annunciare un glifo o il suo nome tecnico, a seconda del comportamento Material/font. Verificare che la semantica risultante sia solo la frase e l’azione utile.
- In `FoglioScelta._Opzione`, il wrapper dichiara `Semantics(button: true)` senza una `label` esplicita; testo figlio (“Spesa”/“Attività”) resta visibile, ma `SuperficieVetro` gestisce il tap. Verificare la semantica risultante end-to-end.
- Emoji sono parte del testo accessibile: alcuni screen reader le nominano (“mano che saluta”, “festa”, “segno di spunta”), aggiungendo parlato. Non hanno label o esclusione semantica dedicata.
- `VisoreFoto` costruisce `Image.network` senza `semanticLabel`. Se la foto contiene informazione non già comunicata, manca un testo alternativo; se è una foto utente decorativa/già descritta, la priorità dipende dal contesto.
- I pulsanti data hanno un’icona e testo/valore nel controllo, ma non sempre un tooltip specifico evidente nel callsite. È opportuno verificare il nome pronunciato in onboarding/modifica attività e spesa.
- La X di eliminazione automatica di `InputChip` è etichettata con `deleteButtonTooltipMessage: 'Togli il filtro'` in [spese_page.dart](lib/spese/spese_page.dart:76), un buon esempio di label esplicita.
- Gli stati pagato/scaduto includono anche etichette testuali e non affidano solo il significato al colore; per le icone di spunta resta utile verificare l’annuncio complessivo per evitare ridondanza.

## 8. Proposta per una futura libreria 3D (non implementata)

1. Definire un **catalogo semantico stabile** separato dal nome della libreria attuale: identificativi per categoria, azione, navigazione e stato (per esempio `category.utilities.water`, `action.delete`, `navigation.home`). Mantenere alias dal mapping esistente per la migrazione.
2. Creare un **registry unico** che associ ogni identificativo a: asset 3D, categoria funzionale, scala nominale, variante, colore/tint consentito, sfondo/contrasto previsto, label accessibile e fallback 2D.
3. Organizzare gli asset per scopo e non per schermata: `navigation/`, `home/`, `utilities/`, `finance/`, `activity/`, `status/`, `actions/`, `attachments/`. Stabilire naming coerente e versionamento dell’asset.
4. Definire una grammatica visiva condivisa (camera, prospettiva, materiale, illuminazione, ombre, saturazione, trasparenza, dettaglio e sfondo) e varianti light/dark. Specificare una regola per rappresentazioni piccole, dove dettagli 3D possono perdere leggibilità.
5. Separare asset statici da eventuali animazioni; fissare budget di dimensione, formati adatti a Flutter e fallback per dispositivi meno potenti o preferenza “riduci movimento”. Preferire immagini raster o asset vettoriali prerenderizzati finché non esiste una necessità concreta di 3D realtime.
6. Mantenere le etichette e la semantica sul widget Flutter, indipendenti dall’asset: l’immagine decorativa non deve diventare l’unico veicolo del significato. Emoji e pittogrammi 3D dovrebbero avere un trattamento uniforme o una decisione esplicita su quali emoji mantenere.
7. Pianificare una migrazione per gruppi: mapping categorie, navigazione, azioni, stati, allegati e poi catalogo/demo; verificare contrasto, leggibilità alle dimensioni reali, dimensionamento testo, prestazioni, dark/light e screen reader prima di rimuovere i fallback Material.

Questa proposta è organizzativa e non include file, codice, generazione di immagini o modifiche al progetto.
