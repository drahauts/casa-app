import 'package:casa/attivita/attivita.dart';
import 'package:casa/attivita/filtri_attivita.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final oggi = DateTime(2026, 11, 29, 15);
  Attivita attivita(
    String id,
    DateTime? scadenza, {
    PrioritaAttivita? priorita,
  }) => Attivita(
    id: id,
    titolo: 'Pulire $id',
    scadenza: scadenza,
    priorita: priorita,
    creataIl: DateTime(2026, 11, 20),
  );
  final lista = [
    attivita('ieri', DateTime(2026, 11, 28)),
    attivita('oggi', DateTime(2026, 11, 29), priorita: PrioritaAttivita.alta),
    attivita('sette', DateTime(2026, 12, 6)),
    attivita('otto', DateTime(2026, 12, 7)),
    attivita('nessuna', null),
  ];
  test('periodi usano giorni locali, includono il settimo giorno e separano ritardi', () {
    final filtri = FiltriAttivita()..periodo = PeriodoAttivita.oggi;
    expect(filtri.applica(lista, oggi).single.id, 'oggi');
    filtri.periodo = PeriodoAttivita.settimana;
    expect(filtri.applica(lista, oggi).map((a) => a.id), ['oggi', 'sette']);
    filtri.periodo = PeriodoAttivita.inRitardo;
    expect(filtri.applica(lista, oggi).single.id, 'ieri');
    filtri.periodo = PeriodoAttivita.senzaScadenza;
    expect(filtri.applica(lista, oggi).single.id, 'nessuna');
  });
  test('ricerca, priorità e intervallo si combinano senza mutare la lista', () {
    final filtri = FiltriAttivita()
      ..testo = ' OGGI '
      ..dal = DateTime(2026, 11, 29)
      ..al = DateTime(2026, 11, 29)
      ..priorita = PrioritaAttivita.alta;
    expect(filtri.applica(lista, oggi).single.id, 'oggi');
    filtri.priorita = PrioritaAttivita.bassa;
    expect(filtri.applica(lista, oggi), isEmpty);
    expect(lista.length, 5);
  });
  test(
    'scadenza decrescente lascia senza data in fondo e creazione è supportata',
    () {
      final filtri = FiltriAttivita()
        ..ordine = OrdineAttivita.scadenzaDecrescente;
      expect(filtri.applica(lista, oggi).first.id, 'otto');
      expect(filtri.applica(lista, oggi).last.id, 'nessuna');
      final recente = Attivita(id: 'nuova', titolo: 'Nuova', creataIl: oggi);
      filtri.ordine = OrdineAttivita.creazioneDecrescente;
      expect(filtri.applica([...lista, recente], oggi).first.id, 'nuova');
      final copia = filtri.copia()..testo = 'altro';
      expect(filtri.testo, isEmpty);
      expect(copia.testo, 'altro');
    },
  );
}
