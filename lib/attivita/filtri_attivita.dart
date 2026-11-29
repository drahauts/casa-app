import '../core/scadenze.dart';
import 'attivita.dart';

enum PeriodoAttivita {
  tutte('Tutte'),
  oggi('Oggi'),
  settimana('7 giorni'),
  inRitardo('In ritardo'),
  senzaScadenza('Senza scadenza');

  const PeriodoAttivita(this.etichetta);
  final String etichetta;
}

enum OrdineAttivita {
  scadenzaCrescente('Scadenza crescente'),
  scadenzaDecrescente('Scadenza decrescente'),
  creazioneCrescente('Creazione crescente'),
  creazioneDecrescente('Creazione decrescente');

  const OrdineAttivita(this.etichetta);
  final String etichetta;
}

class FiltriAttivita {
  String testo = '';
  PeriodoAttivita periodo = PeriodoAttivita.tutte;
  DateTime? dal;
  DateTime? al;
  PrioritaAttivita? priorita;
  OrdineAttivita ordine = OrdineAttivita.scadenzaCrescente;

  bool get avanzati =>
      dal != null ||
      al != null ||
      priorita != null ||
      ordine != OrdineAttivita.scadenzaCrescente;
  bool get attivi =>
      testo.trim().isNotEmpty || periodo != PeriodoAttivita.tutte || avanzati;
  FiltriAttivita copia() => FiltriAttivita()
    ..testo = testo
    ..periodo = periodo
    ..dal = dal
    ..al = al
    ..priorita = priorita
    ..ordine = ordine;

  List<Attivita> applica(List<Attivita> originali, DateTime oggi) {
    final risultati = originali.where((a) {
      final data = a.scadenza;
      final giorni = data == null ? null : giorniAllaScadenza(data, oggi);
      final nelPeriodo = switch (periodo) {
        PeriodoAttivita.tutte => true,
        PeriodoAttivita.oggi => giorni == 0,
        PeriodoAttivita.settimana =>
          giorni != null && giorni >= 0 && giorni <= 7,
        PeriodoAttivita.inRitardo => giorni != null && giorni < 0,
        PeriodoAttivita.senzaScadenza => data == null,
      };
      return nelPeriodo &&
          a.titolo.toLowerCase().contains(testo.trim().toLowerCase()) &&
          (priorita == null || a.priorita == priorita) &&
          (dal == null ||
              data != null && giorniAllaScadenza(data, dal!) >= 0) &&
          (al == null || data != null && giorniAllaScadenza(data, al!) <= 0);
    }).toList();
    risultati.sort((a, b) {
      if (ordine == OrdineAttivita.creazioneCrescente ||
          ordine == OrdineAttivita.creazioneDecrescente) {
        final confronto = a.creataIl.compareTo(b.creataIl);
        return confronto == 0
            ? a.id.compareTo(b.id)
            : ordine == OrdineAttivita.creazioneCrescente
            ? confronto
            : -confronto;
      }
      if (a.scadenza == null && b.scadenza != null) return 1;
      if (a.scadenza != null && b.scadenza == null) return -1;
      final confronto = a.scadenza?.compareTo(b.scadenza ?? a.scadenza!) ?? 0;
      if (confronto != 0) {
        return ordine == OrdineAttivita.scadenzaCrescente
            ? confronto
            : -confronto;
      }
      final ora = (a.inizioMinuti ?? a.fineMinuti ?? 1440).compareTo(
        b.inizioMinuti ?? b.fineMinuti ?? 1440,
      );
      if (ora != 0) return ora;
      final creazione = a.creataIl.compareTo(b.creataIl);
      return creazione == 0 ? a.id.compareTo(b.id) : creazione;
    });
    return risultati;
  }
}
