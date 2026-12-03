# Piano — Home con orbita dei moduli

Specifica: [docs/specs/2026-12-03-home-orbita.md](../specs/2026-12-03-home-orbita.md) · Branch: `feature/home-spaziale`

1. **Calcolo dell'orbita (TDD).** Funzione pura `calcolaOrbita` in `lib/principale/schermate/orbita_moduli.dart`: dato lo spazio, le misure di moduli e centro e il numero di moduli, restituisce i rettangoli di ogni elemento e i raggi dell'ellisse. Test: nessuna sovrapposizione e tutto dentro la larghezza, da 272 a 432 px e con testo fino a 1,5×; primo modulo in alto a sinistra; altezza che cresce con il testo.
2. **Widget `OrbitaModuli`.** `LayoutBuilder` + `Stack`, misura delle etichette con il `TextScaler` corrente, ellisse e puntini con `CustomPainter` e colori del tema, moduli toccabili con feedback e semantica da pulsante.
3. **Home.** Spostare `home_personale_page.dart` in `lib/principale/schermate/`; sostituire riquadro Case e griglia con l'orbita; selettore e Casa centrale non toccabili; nuovo callback `onAttivita`.
4. **Ponte Attività.** `SchermataPrincipale` accetta una richiesta di scheda (`RichiestaScheda`); `SchermataCasa` sceglie l'icona di ingresso (Wallet o Attività) e passa la richiesta; `app.dart` aggiornato.
5. **Test.** Aggiornare i test della Home (tocchi, stato neutro, layout 320/390/480 a 1,5×), aggiungere il test del ponte Attività e dei tocchi senza effetto; rigenerare i golden della Home (cambio voluto).
6. **Verifica (G5).** `flutter analyze`, `flutter test`, screenshot nel browser in chiaro e scuro.
7. **Consegna.** Commit, push, PR verso `develop`.
