# Piano: Attività come modulo separato dal Wallet

Specifica: [2026-12-03-attivita-modulo.md](../specs/2026-12-03-attivita-modulo.md)

1. **Rotte.** `DestinazioneCasa.attivita('/attivita')`; test del redirect.
2. **Precaricati una volta sola.** `DatiCasaPrecaricati.prendiSpese` /
   `prendiAttivita`; test.
3. **Provider dei controller.** `lib/principale/moduli_casa.dart` con
   `speseCasaProvider(homeId)`, `attivitaCasaProvider(homeId)` e le funzioni
   `apriAttivita` / `apriSpesa`; build_runner.
4. **Kit.** `SchedaCasa` senza `attivita`; `BarraCasa` con il + sempre al
   centro; `PiuGalleggiante`; via `foglio_scelta.dart` (Kit, catalogo, test).
5. **Wallet.** `SchermataPrincipale` senza scheda Attività né
   `RichiestaScheda`; + → nuova spesa; "Vedi tutte" → `onAttivita`; controller
   dai provider.
6. **Pagina Attività.** `lib/attivita/schermate/modulo_attivita_page.dart` e
   `lib/principale/schermata_attivita.dart`.
7. **SchermataCasa e router.** Destinazione `attivita` con l'icona del
   calendario, Wallet e Attività montati insieme dietro la transizione;
   `PaginaCasa` collega `attivitaBuilder` e "Vedi tutte" al router.
8. **Test.** Adattare `schermata_principale_test`, `home_personale_test`
   (via i test del ponte, nuovi test), `ingresso_wallet_test`,
   `precaricamento_casa_test`, `navigazione_test`, `router_test`,
   `stato_vuoto_illustrato_test` (golden aggiornati di proposito).
9. **Verifica (G5).** build_runner, `flutter analyze`, `flutter test` completo.
10. **Consegna.** Commit, push, PR verso `refactor/fondamenta-architettura`
    (finché la PR #11 non è unita), riepilogo per il PO. Nessuna PR unita.
