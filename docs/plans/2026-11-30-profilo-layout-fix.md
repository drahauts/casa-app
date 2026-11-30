# Correzione del contenitore Profilo

**Obiettivo:** mantenere il contenuto originale di `ImpostazioniPage` del Wallet,
correggendo esclusivamente l'integrazione nella navigazione personale.

**Causa:** Profilo ha un proprio Scaffold e un footer opaco con Esci e barra.
Questo riduce l'area del contenuto e interrompe lo sfondo dietro la navigazione.
I test precedenti controllavano l'assenza di overflow, non la continuità del
contenitore né l'accessibilità di tutto il contenuto scrollabile.

**Soluzione:** un solo Scaffold principale in `SchermataCasa` per Home e Profilo,
un solo `SfondoCasa` a tutta altezza e la stessa istanza di `BarraPersonale`.
Home diventa il contenuto di quel contenitore. Il Profilo originale espone una
modalità integrata senza Scaffold proprio, usando gli stessi widget, titolo
"Impostazioni", spaziature, avatar, dati Casa, copia e logica di logout.
Solo in questa modalità Esci è alla fine della lista. La SafeArea riserva
alla barra lo spazio effettivo, fuori dall'area scrollabile. La modalità
standalone resta identica alla schermata originale del Wallet.

## Verifiche

- [x] Riprodurre con test il footer Esci esterno alla lista e il cambio di Scaffold.
- [x] Condividere il contenitore Home/Profilo preservando il Wallet e la cronologia.
- [x] Riutilizzare il Profilo originale e rendere Esci scrollabile nella shell.
- [x] Verificare rettangoli della barra e voci identici tra Home e Profilo.
- [x] Verificare tutti i contenuti e logout a 320 px, 390 px e in orizzontale,
  con temi chiaro/scuro, testo ingrandito e safe area.
- [x] Ispezionare i golden aggiornati, eseguire analisi, test e revisione.

**Esito:** `flutter analyze` senza problemi; tutti i 100 test pertinenti superati.
Golden Profilo controllati nei due temi, inclusa la posizione dopo lo scorrimento.
Golden Home approvati superati senza aggiornare i file. Il test del viewport
impedisce che la lista del Profilo venga dipinta dietro la barra; i test responsivi
verificano che nome Casa, codice, istruzioni ed Esci siano visibili e raggiungibili.
Revisione indipendente senza rilievi concreti.

**Git:** restare su `feature/new-home`; nessun commit e nessun push.

La richiesta successiva autorizza il commit di tutte le modifiche, il push,
la PR e il merge verso `develop`, seguiti dalla build IPA. Il vincolo sopra
descrive l'esecuzione iniziale ed è sostituito da questa autorizzazione.

La prima CI della PR ha rilevato differenze del 3,67–3,69% nei due golden a
fondo lista. I confronti PNG del runner confermano layout identico e differenze
limitate ai bordi dei glifi. Per questi due casi sono stati aggiunti riferimenti
Linux dedicati, controllati visivamente; la tolleranza globale resta al 3%.
La CI conserva come artifact i confronti dei golden falliti per future diagnosi.
