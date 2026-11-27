# Kit UI di Casa: documento di design

Data: 27/11/2026 · Versione: 1 · Stato: **approvato** dallo sviluppatore (27/11/2026)

> Completa la spec principale ([2026-11-27-assistente-casa-design.md](2026-11-27-assistente-casa-design.md)). Lì, al §8, "tema grafico" e "dettagli grafici" erano lasciati a chi costruisce: questo documento li definisce.
>
> Come nella spec, *"(scelta del designer)"* indica una decisione proposta da Claude e non chiesta esplicitamente dallo sviluppatore: va controllata durante la lettura.

## 1. Perché lo facciamo

- **Avere una base comune per tutte le schermate.** Il kit UI è l'insieme di **token** (valori con un nome: colori, testi, spazi, raggi) e **componenti** riutilizzabili (card, righe, pulsanti…). Ogni schermata usa solo questi pezzi, così l'app ha lo stesso aspetto ovunque.
- **Che sensazione deve dare:** l'app deve sembrare **innovativa**, con una UI **pulita e moderna** (parole dello sviluppatore).
- **Per chi:** lo sviluppatore (iPhone), la sua ragazza (versione web) e il padre (Android). Il kit deve funzionare bene per tutti e tre, anche per chi non è abituato alle app "tech".
- **Per imparare:** il codice del kit lo scrive **Claude** *(decisione dello sviluppatore, 27/11)*, come nelle fasi 0–2. Come per il resto del progetto (spec §4), il codice si scrive **un pezzo alla volta**, con una spiegazione per ogni pezzo e la conferma dello sviluppatore prima di andare avanti. Il piano di lavoro va diviso in passi piccoli di questo tipo.

## 2. Riferimento visivo

Lo stile nasce da tre giri di bozze (stili A–F nel browser) e da un'immagine scelta dallo sviluppatore. In breve è un **"bento" su vetro scuro**:

- **sfondo** quasi nero con due **bagliori** sfocati, uno viola in alto a sinistra e uno azzurro a destra;
- **card del totale** di vetro semi-trasparente, con l'importo grande in **sfumatura** bianco → lilla → azzurro e delle **chip** sotto;
- **riquadri delle categorie** ("bento", 2 colonne) di vetro **colorato**, uno per categoria, con l'icona in un quadratino;
- **righe** di vetro scuro per le liste;
- **barra di navigazione che galleggia**, con il **+ rotondo in sfumatura** viola→azzurro rialzato al centro.

Esiste anche un **tema chiaro**, con la stessa struttura su sfondo lilla chiarissimo. L'app segue l'impostazione del telefono.

> L'immagine di riferimento **non** va nella repo, perché contiene un nome. Va tenuta in Figma o in locale. Le bozze HTML stanno in `.superpowers/brainstorm/`, che è ignorata da git.

```
┌──────────────────────────────┐
│ Bentornato,              (⚙) │
│ Danila 👋                    │
│ ╭──────────────────────────╮ │
│ │ Da pagare a novembre     │ │
│ │ ~1.083,90 €              │ │  ← sfumatura
│ │ [1 scaduta][4 spese][1 stimata]
│ ╰──────────────────────────╯ │
│ ╭───────────╮ ╭───────────╮  │
│ │🏢 Scaduta │ │🏠         │  │  ← riquadri categoria
│ │Condominio │ │Affitto    │  │
│ │120,00 €   │ │850,00 €   │  │
│ ╰───────────╯ ╰───────────╯  │
│ ╭───────────╮ ╭───────────╮  │
│ │💡 Luce    │ │📶 Internet│  │
│ │~84,00 €   │ │29,90 €    │  │
│ ╰───────────╯ ╰───────────╯  │
│ In scadenza        Vedi tutte›│
│ ▢ Condominio  Scad. 25 nov 120,00 €
│ ▢ Affitto     1 dic      850,00 €
│ Da fare                  2 › │
│ ☐ Riparare il rubinetto      │
│ ╭──────────(+)─────────────╮ │
│ │ Home  Spese   Attività Storico│
│ ╰──────────────────────────╯ │
└──────────────────────────────┘
```

## 3. Obiettivi

1. **Due temi, scuro e chiaro**, che seguono l'impostazione del telefono (`ThemeMode.system`).
2. **Token con un nome** per colori, testi, spazi, raggi ed effetti. I componenti non contengono mai valori scritti a mano.
3. **Componenti riutilizzabili** per tutte le schermate della spec (§7.5).
4. **Leggibile per tutti:** contrasto minimo WCAG AA e testo che si può ingrandire (vedi §9).
5. **Un "catalogo" dei componenti** dentro l'app, solo in modalità debug, che mostra ogni componente nei due temi *(scelta del designer: serve per vedere il kit mentre lo si costruisce e per i test dei widget)*.

## 4. Cosa NON facciamo (per ora)

- Nessuna scelta manuale del tema nelle Impostazioni: si segue il telefono *(scelta del designer: si aggiunge facilmente più avanti, perché `themeMode` è un solo parametro)*.
- Nessun layout per tablet o desktop. Sul web l'app resta larga come un telefono e centrata *(scelta del designer)*.
- Nessuna animazione elaborata: solo transizioni brevi (vedi §6.8).
- Nessuna icona disegnata a mano: si usano le icone Material arrotondate.
- Nessuna libreria UI esterna (vedi §5).

## 5. Cosa sarebbe un fallimento (anche se "funziona")

- **Testo illeggibile** sul vetro o sui riquadri colorati: per esempio il rosso su rosa o il testo chiaro sul giallo.
- **Il colore come unico segnale:** una spesa scaduta si deve capire anche senza vedere il rosso, per esempio dalla parola "Scaduta".
- **Colori o misure scritti a mano** nei widget (`Color(0xFF…)` o `16` dentro una schermata): il tema chiaro si romperebbe.
- **App lenta sul telefono Android del padre** per colpa delle sfocature (vedi §6.6).
- **Layout che si rompe** quando il testo del telefono è ingrandito.
- **Schermate che sembrano di app diverse:** un componente fatto "al volo" in una schermata invece di usare il kit.

## 6. Approcci considerati

| Strada | Come | Pro | Contro |
|---|---|---|---|
| **1. Material 3 su misura ✅** | Widget di Flutter (`NavigationBar`, `FilledButton`, `TextField`…) vestiti con il nostro tema: `ColorScheme` + una `ThemeExtension` per i token nostri | Scuro/chiaro, accessibilità e comportamenti nativi già pronti; è il modo standard nei progetti di lavoro | Alcuni pezzi (barra che galleggia, + rialzato, vetro) vanno costruiti a mano |
| 2. Tutto custom | Ogni componente scritto da zero con una nostra classe di token | Controllo totale | Molto più codice; focus, accessibilità e animazioni da rifare da soli |
| 3. Libreria UI esterna | Un pacchetto con componenti già fatti | Si parte più in fretta | Lo stile vetro/bento va forzato; si impara la libreria invece di Flutter |

**Scelta dello sviluppatore: strada 1.**

## 7. Token

I valori sono un punto di partenza: si possono ritoccare nel kit, ma i **nomi** e i **ruoli** restano questi.

### 7.1 Colori di base

| Token | Scuro | Chiaro | Uso |
|---|---|---|---|
| `sfondo` | `#0A0A14` | `#F6F4FC` | sfondo di tutte le schermate |
| `bagliore1` | `#8B5CF6` al 55% | `#8B5CF6` al 22% | bagliore viola, in alto a sinistra |
| `bagliore2` | `#0EA5E9` al 35% | `#0EA5E9` al 18% | bagliore azzurro, a destra |
| `vetro` | bianco al 6% | bianco al 75% | riempimento di card, righe e barra |
| `vetroBordo` | bianco al 14% | `#8B5CF6` al 18% | bordo di 1 px delle superfici di vetro |
| `testo` | `#F4F4F5` | `#18181B` | testo principale |
| `testoSecondario` | `#A1A1AA` | `#52525B` | date, didascalie, etichette |
| `primario` | `#8B5CF6` | `#6D28D9` | link ("Vedi tutte"), indicatore della barra, focus, switch |
| `primarioPieno` | `#7C3AED` | `#6D28D9` | sfondo del pulsante principale con testo bianco *(il bianco su `#8B5CF6` arriva solo a ~4,2:1, sotto il minimo di 4,5:1; su `#7C3AED` supera 5:1)* |
| `sfumatura` | `#8B5CF6` → `#0EA5E9` | uguale | **solo** nel + e nell'avatar senza foto *(scelta del designer: se la sfumatura è ovunque non attira più l'occhio)* |
| `sfumaturaTotale` | bianco → `#C4B5FD` → `#7DD3FC` | `#4C1D95` → `#7C3AED` → `#0369A1` | numero del totale |
| `errore` | `#DC2626` (sfondo) + testo bianco | uguale | badge "Scaduta", pulsanti distruttivi |
| `erroreTesto` | `#F87171` | `#B91C1C` | testo "Scaduta il 25 nov", messaggi di errore nei campi |
| `successo` | `#34D399` | `#047857` | "Pagata", "Fatta" |

In Flutter i colori di base diventano il `ColorScheme` (per esempio `primary`, `surface`, `onSurface`, `error`). Gli altri (bagliori, vetro, sfumature) vanno nella `ThemeExtension`.

### 7.2 Colori delle categorie

Le categorie di spesa sono **8** (spec §7.3). Ognuna ha un colore e un'icona. Colore e icona vanno **sempre insieme**: il colore da solo non basta mai (§5).

| Categoria | Colore base | Icona (`Icons.*`) |
|---|---|---|
| affitto | blu `#3B82F6` | `home_rounded` |
| condominio | rosa `#EC4899` | `apartment_rounded` |
| luce | giallo `#EAB308` | `lightbulb_rounded` |
| gas | arancione `#F97316` | `local_fire_department_rounded` |
| acqua | ciano `#06B6D4` | `water_drop_rounded` |
| internet | verde `#10B981` | `wifi_rounded` |
| manutenzione | terra `#B45309` | `build_rounded` |
| altro | ardesia `#64748B` | `category_rounded` |

*(Scelta del designer: colori e icone di gas, acqua, manutenzione e altro, che non erano nelle bozze.)*

Come si usa il colore base nei riquadri:
- **Scuro:** sfumatura a 160° dal colore base al ~60% a una versione molto più scura al ~45%, sopra lo `sfondo`. Il bordo è bianco al 22%, il testo **bianco**.
- **Chiaro:** sfumatura dal pastello più chiaro (tono 100) al pastello (tono 200). Il bordo è nero al 5%, il testo `testo`.
- **Regola:** il colore della categoria non si usa mai per il testo, solo per gli sfondi e i quadratini delle icone.

### 7.3 Tipografia

- **Font:** *Plus Jakarta Sans*, incluso nell'app come file (asset) e non scaricato da internet *(scelta del designer: è arrotondato e moderno come nel riferimento; da file funziona uguale su iOS, Android e web)*.
- **Numeri degli importi** con cifre a larghezza fissa (`FontFeature.tabularFigures()`), così gli importi in colonna restano allineati.

| Token | Dimensione / peso | Uso |
|---|---|---|
| `totale` | 34 / ExtraBold (800), spaziatura -2% | importo della card del totale |
| `saluto` | 24 / ExtraBold (800) | nome nel saluto, titoli delle schermate |
| `importoRiquadro` | 19 / ExtraBold (800) | importo nei riquadri delle categorie |
| `titoloSezione` | 14 / Bold (700) | "In scadenza", "Da fare" |
| `corpo` | 14 / Medium (500) | titoli delle righe, testo dei campi |
| `importoRiga` | 14 / Bold (700) | importo a destra nelle righe |
| `etichetta` | 12 / SemiBold (600) | nomi delle categorie, etichette sopra i campi |
| `didascalia` | 12 / Regular (400) | date, "1 spesa · stimata" |
| `chip` | 11 / SemiBold (600) | chip e badge |

Questi token si mappano sul `TextTheme` di Material: `totale` → `displaySmall`, `saluto` → `headlineSmall` e così via. La mappatura precisa la decide chi costruisce.

### 7.4 Spazi

Una scala a passi di 4: `xs 4` · `s 8` · `m 12` · `l 16` · `xl 24` · `xxl 32`.
- margine laterale delle schermate: `l` (16);
- distanza tra i riquadri del bento e tra le righe: `m` (12) e `s` (8);
- spazio interno di card e riquadri: `l` (16) e `m` (12).

### 7.5 Raggi

`piccolo 10` (quadratino dell'icona) · `medio 16` (righe, campi di testo) · `grande 20` (riquadri delle categorie) · `extra 24` (card del totale, barra, fogli dal basso) · `pillola` (chip, badge).

### 7.6 Vetro, bagliori e ombre

- **Vetro "finto" come regola:** riempimento `vetro` + bordo `vetroBordo` di 1 px, **senza sfocatura** *(scelta del designer: `BackdropFilter` costa molto sui telefoni economici e sul web; sullo sfondo scuro la differenza quasi non si vede)*.
- **Sfocatura vera solo sulla barra di navigazione** (sigma ~12), perché ci passa sotto il contenuto quando si scorre.
- **Bagliori:** due gradienti radiali fissi dietro il contenuto, uguali in tutte le schermate principali. Non si muovono quando si scorre.
- **Ombre:** solo il + ha un alone colorato (viola al 50%, blur 24). Nel tema chiaro card e barra hanno un'ombra lilla molto leggera.

### 7.7 Icone

- Icone Material arrotondate (`Icons.*_rounded`). **Niente emoji nell'interfaccia** *(le emoji delle bozze erano solo segnaposto)*, tranne il 👋 del saluto, che è testo.
- Barra di navigazione: `home_rounded` · `euro_rounded` · `task_alt_rounded` · `history_rounded`. Impostazioni: `settings_rounded`.
- Ogni icona senza testo accanto ha un'etichetta per lo screen reader (`Semantics` o `tooltip`).

### 7.8 Movimento

- Durata `breve 150 ms` e `media 250 ms`, curva `easeOutCubic`.
- Si anima solo: cambio di scheda della barra, comparsa dei fogli dal basso, segno di spunta su "pagata"/"fatta".
- Si rispetta l'impostazione "riduci movimento" del telefono (`MediaQuery.disableAnimations`).

## 8. Componenti

Per ognuno: com'è fatto, gli stati e dove si usa. I nomi sono una proposta.

### 8.1 Base

- **`SfondoCasa`:** lo `sfondo` più i due bagliori. Avvolge ogni schermata principale.
- **`SuperficieVetro`:** il "mattone" di base: riempimento, bordo e raggio come parametri. Card, righe e barra sono costruite sopra questo.

### 8.2 Dashboard

- **`Saluto`:** "Bentornato," (`didascalia`) e sotto "{nome} 👋" (`saluto`). A destra c'è il **`PulsanteImpostazioni`**: un cerchio di vetro da 40 px con l'icona.
- **`CardTotale`:**
  - etichetta "Da pagare a {mese}", importo (`totale`, `sfumaturaTotale`) e una fila di chip;
  - se c'è almeno un importo stimato, l'importo ha davanti "~" (spec §7.4);
  - chip: "{n} scadute" (variante errore, solo se n > 0), "{n} spese" e "{n} stimate" (solo se n > 0);
  - stato vuoto: "0,00 €" e la chip "Tutto pagato 🎉" in variante successo *(scelta del designer)*.
- **`RiquadroCategoria`:**
  - quadratino dell'icona, nome della categoria, **totale del mese** per quella categoria e sotto "{n} spese" (+ " · stimata" se serve);
  - badge "Scaduta" in alto a destra (bianco su `errore`) se almeno una spesa della categoria è scaduta;
  - si mostrano **solo le categorie con spese da pagare entro fine mese**, ordinate per la scadenza più vicina, in una griglia a 2 colonne *(scelta del designer)*;
  - toccando un riquadro si apre la schermata Spese filtrata per quella categoria *(scelta del designer)*.
- **`IntestazioneSezione`:** titolo (`titoloSezione`) e, a destra, un'azione facoltativa ("Vedi tutte ›" oppure "2 ›") in `primario`.

### 8.3 Righe delle liste

- **`RigaSpesa`:** quadratino dell'icona della categoria, titolo, riga sotto (data/stato) e importo a destra. Stati:
  - *da pagare:* data breve ("1 dic");
  - *scaduta:* "Scaduta il 25 nov" in `erroreTesto` e semibold;
  - *stimata:* importo con "~" e "· stimato" dopo la data;
  - *pagata* (Storico): icona di spunta in `successo` e "Pagata il 3 nov da {nome}".
- **`RigaAttivita`:** casella arrotondata (raggio 7) a sinistra, titolo e, se c'è, la scadenza sotto. Stati:
  - *aperta:* casella vuota;
  - *fatta* (Storico): casella piena in `successo` e "Fatta il … da …".

  Toccando la casella si segna come fatta *(scelta del designer)*; toccando il resto della riga si apre il dettaglio.
- Nella Dashboard: **"In scadenza"** mostra al massimo **3** spese (prima le scadute, poi per data) e **"Da fare"** al massimo **3** attività *(scelta del designer)*.

### 8.4 Navigazione

- **`BarraCasa`:**
  - barra di vetro con sfocatura, che galleggia a 12 px dai bordi, alta 62, raggio `extra`;
  - 4 voci (Home · Spese · Attività · Storico) con il **`PulsantePiu`** in mezzo;
  - la voce attiva ha testo `testo`, peso 600 e un trattino di 22×3 px in `primario` sotto; le altre sono in `testoSecondario`;
  - *(scelta del designer:* va costruita a mano (un widget nostro) e non con `NavigationBar`, che non permette il + al centro; deve comunque esporre le voci allo screen reader come schede*)*.
- **`PulsantePiu`:** cerchio di 52 px in `sfumatura`, icona `add_rounded` bianca, alone viola, rialzato di metà altezza sopra la barra. Apre il **`FoglioScelta`**.
- **`FoglioScelta`:** foglio dal basso (`showModalBottomSheet`) di vetro, con la domanda "Cosa vuoi aggiungere?" e due grandi opzioni: **Spesa** (`euro_rounded`) e **Attività** (`task_alt_rounded`).

### 8.5 Pulsanti, campi e controlli (Material vestiti dal tema)

- **Pulsante principale** (`FilledButton`): pieno in `primarioPieno` (tinta unita, senza sfumatura), testo bianco, alto 52, raggio `medio`. Disabilitato al 40% di opacità (spec, fase 2: disabilitato mentre una richiesta è in corso). Mentre è "occupato" mostra un piccolo indicatore di caricamento al posto del testo.
- **Pulsante secondario** (`OutlinedButton`): bordo `vetroBordo`, testo `testo`.
- **Pulsante testo** (`TextButton`): `primario`. Si usa per "Salta", "Vedi tutte".
- **Pulsante distruttivo:** come il principale, ma in `errore`. Si usa per "Esci dalla casa" ed "Elimina".
- **Campo di testo** (`TextField` con `InputDecorationTheme`):
  - riempito in `vetro`, bordo `vetroBordo`, raggio `medio`;
  - etichetta sopra; con il focus il bordo diventa `primario`; in errore bordo e messaggio in `erroreTesto`.
- **`CampoImporto`:** tastiera numerica con la virgola, "€" a destra, formato italiano.
- **Selettore della data** (`showDatePicker`) in italiano, con il tema del kit.
- **`SegmentedButton`:** per "Crea account / Accedi" (fase 2) e per "Per mese / Per categoria" (Spese).
- **Schede** (`TabBar`): per "Crea casa / Entra con un codice".
- **`Switch`:** per "Face ID" nelle Impostazioni, acceso in `primario`.
- **Chip di filtro** (`FilterChip`): nello Storico, per tipo, categoria e periodo.
- **Campo di ricerca** (`SearchBar`): nello Storico.

### 8.6 Altro

- **`AvatarCasa`:** foto rotonda; se manca, l'iniziale del nome in bianco su `sfumatura`. Misure 36 (liste) e 72 (Impostazioni e onboarding).
- **Chip / badge** (`ChipCasa`): varianti *neutra*, *errore*, *successo*, *stimata*.
- **`StatoVuoto`:** icona grande in `testoSecondario`, una frase e un pulsante facoltativo. Per esempio "Nessuna spesa da pagare" con "Aggiungi spesa".
- **Caricamento:** riquadri "fantasma" (*skeleton*) della stessa forma dei componenti nella Dashboard e nelle liste; `CircularProgressIndicator` in `primario` altrove *(scelta del designer)*.
- **`BannerConnessione`:** striscia in alto "Nessuna connessione" (spec §3), su `errore`.
- **Messaggi brevi** (`SnackBar`): di vetro, raggio `medio`, per esempio "Spesa salvata".

### 8.7 Schermate secondarie, moduli e dialoghi

*(Tutta la sezione è una scelta del designer: le bozze coprivano solo la Dashboard.)* Il kit contiene i pezzi **generici** che servono a queste schermate. La disposizione precisa di ogni schermata si decide nella fase in cui la si costruisce (spec §7.6), usando solo i pezzi del kit.

- **Schermate secondarie** (moduli, dettagli, Impostazioni): stesso `SfondoCasa` con i bagliori, ma **senza** la barra in basso. In alto c'è una **`IntestazioneCasa`**: freccia indietro in un cerchio di vetro da 40 px a sinistra, titolo (`saluto`) e un'azione facoltativa a destra (per esempio "Salva" o l'icona del cestino).
- **Onboarding:** le schermate usano `SfondoCasa`, un titolo grande (`saluto`), una frase in `testoSecondario`, il contenuto e il pulsante principale in fondo. In alto c'è un **`IndicatorePassi`**: puntini, con quello attivo allungato in `primario`. La schermata di benvenuto ha il nome "Casa" in `sfumaturaTotale` al posto del totale.
- **`SelettoreCategoria`:** griglia di 8 "pastiglie" (quadratino dell'icona + nome) nei colori delle categorie. Quella scelta ha il bordo in `primario` di 2 px e un segno di spunta.
- **Ricorrenza:** un menu a tendina (`DropdownMenu`) vestito dal tema. **Importo variabile:** uno `Switch` con l'etichetta.
- **`AnteprimaAllegato`:** riquadro di 72×72 px con raggio `medio`. Per una foto mostra la miniatura, per un PDF l'icona `picture_as_pdf_rounded` e il nome del file. C'è anche un pulsante "+ Aggiungi allegato" della stessa misura, con il bordo tratteggiato.
- **`CollegamentoSpesaAttivita`:** una riga di vetro con l'icona `link_rounded`, il titolo dell'elemento collegato e la freccia ›. Toccandola si apre l'altro dettaglio.
- **Impostazioni:**
  - gruppi di righe di vetro (`RigaImpostazione`: icona, testo, valore o `Switch` o freccia a destra);
  - **`CardCodiceInvito`:** il codice in grande, con le lettere spaziate e cifre a larghezza fissa, più i pulsanti "Copia" e "Rigenera";
  - lista dei membri con `AvatarCasa` e il ruolo (proprietario / membro).
- **`DialogoConferma`** (`AlertDialog` vestito dal tema): titolo, frase e due pulsanti, "Annulla" (testo) e l'azione (principale, o distruttivo se cancella qualcosa). Si usa per annullare il "pagata" (spec §7.4), per eliminare e per uscire dalla casa.

## 9. Regole che valgono ovunque

- **Contrasto (WCAG AA):** almeno **4,5:1** per il testo normale e **3:1** per il testo grande (≥ 18 bold) e per le icone o i bordi che servono a capire qualcosa. Ogni coppia testo/sfondo del kit va verificata nei due temi, compresi i riquadri delle 8 categorie.
- **Ingrandimento del testo:** l'app segue la dimensione del testo del telefono **fino a 1,5×**; oltre si ferma a 1,5× (`MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5)`). Fino a quel valore il layout deve reggere senza tagliare importi né sovrapporre testi. Da 1,3× in su il bento passa a **1 colonna** *(scelte del designer: 1,5× copre chi legge male, come potrebbe servire al padre, senza dover progettare ogni componente per il 2× e oltre)*.
- **Aree da toccare:** almeno **48×48** px.
- **Formati in italiano:**
  - importi "1.083,90 €" e stimati "~84,00 €";
  - date brevi "25 nov", lunghe "25 novembre 2026";
  - mese nel totale "Da pagare a novembre".

  Si usa `intl` con `locale: 'it_IT'`.
- **Testi dell'interfaccia** in italiano, gli stessi della spec e del piano della fase 2 (per esempio la tabella degli errori).

## 10. Come si traduce in Flutter (deciso)

- `MaterialApp(theme: temaChiaro, darkTheme: temaScuro, themeMode: ThemeMode.system)`, con `useMaterial3: true`.
- **`ColorScheme`** costruito a mano per i due temi a partire dalla §7.1 (non generato con `fromSeed`, che darebbe altri colori).
- **`ThemeExtension<CasaColori>`** per bagliori, vetro, sfumature, colori delle categorie ed `erroreTesto`/`successo`. Si legge con `Theme.of(context).extension<CasaColori>()!`.
- **Spazi, raggi e durate** come costanti in una classe (sono uguali nei due temi).
- I **componenti Material** (`FilledButton`, `TextField`, `Switch`, `SnackBar`…) si vestono nel tema (`filledButtonTheme`, `inputDecorationTheme`…) e non uno per uno nelle schermate.
- I **componenti nostri** (§8) sono widget in una cartella dedicata del kit, per esempio `lib/ui/`.

## 11. Lasciato a chi costruisce

- La struttura precisa delle cartelle e dei file del kit, e i nomi delle classi, se diversi da quelli proposti.
- La mappatura esatta tra i token di testo e il `TextTheme`.
- I valori esatti dei colori scuri dei riquadri, purché rispettino il contrasto (§9).
- Come sono fatti i test (golden test o widget test sul catalogo).
- **Rapporto con la fase 2 (aggiornato il 27/11):** il kit si costruisce **dopo** la fase 2 e **prima** della fase 3. Le schermate dell'onboarding e la Home provvisoria esistono già, con un tema provvisorio (`ThemeData(colorSchemeSeed: Colors.teal)` in `lib/app.dart`). Il kit sostituisce quel tema; poi quelle schermate vanno **ritoccate** per usare i pezzi del kit (`SfondoCasa`, `IndicatorePassi`, `AvatarCasa`, `CardCodiceInvito`…), senza cambiare la loro logica né i test esistenti.

## 12. Riepilogo delle scelte del designer da controllare

1. Niente scelta manuale del tema, si segue il telefono (§4).
2. Sul web l'app resta larga come un telefono (§4).
3. Il catalogo dei componenti, solo in debug (§3).
4. La sfumatura solo nel + e nell'avatar; il pulsante principale in tinta unita (§7.1, §8.5).
5. Colori e icone di gas, acqua, manutenzione e altro (§7.2).
6. Il font Plus Jakarta Sans, incluso come file (§7.3).
7. Il vetro senza sfocatura, tranne sulla barra (§7.6).
8. I riquadri mostrano solo le categorie con spese da pagare entro fine mese, e al tocco aprono Spese filtrata (§8.2).
9. Al massimo 3 righe in "In scadenza" e in "Da fare" (§8.3).
10. Toccando la casella l'attività è subito "fatta" (§8.3).
11. La barra costruita a mano invece di `NavigationBar` (§8.4).
12. Lo stato "Tutto pagato 🎉" e lo skeleton nel caricamento (§8.2, §8.6).
13. I pezzi per le schermate secondarie, i moduli, le Impostazioni e i dialoghi (§8.7).
14. Il testo ingrandibile fino a 1,5×, con il bento a 1 colonna da 1,3× (§9).
15. Il colore `primarioPieno` per il pulsante principale, per rispettare il contrasto (§7.1).
