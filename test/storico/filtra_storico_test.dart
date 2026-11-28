import 'package:casa/attivita/attivita.dart';
import 'package:casa/core/categoria_spesa.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/storico/voce_storico.dart';
import 'package:flutter_test/flutter_test.dart';

Spesa pagata(
  String id,
  String titolo,
  DateTime quando, {
  CategoriaSpesa categoria = CategoriaSpesa.altro,
  String? note,
}) => Spesa(
  id: id,
  titolo: titolo,
  importo: 10,
  categoria: categoria,
  scadenza: quando,
  note: note,
  pagataIl: quando,
);

Attivita fatta(String id, String titolo, DateTime quando, {String? desc}) =>
    Attivita(
      id: id,
      titolo: titolo,
      descrizione: desc,
      fattaIl: quando,
      creataIl: DateTime(2026, 1, 1),
    );

void main() {
  final oggi = DateTime(2026, 11, 28);
  final voci = <VoceStorico>[
    VoceAttivita(fatta('a1', 'Riparare il rubinetto', DateTime(2026, 11, 20))),
    VoceSpesa(
      pagata(
        's1',
        'Idraulico',
        DateTime(2026, 11, 21),
        categoria: CategoriaSpesa.manutenzione,
        note: 'fattura n. 12',
      ),
    ),
    VoceSpesa(
      pagata(
        's2',
        'Bolletta',
        DateTime(2026, 9, 1),
        categoria: CategoriaSpesa.luce,
      ),
    ),
    VoceAttivita(
      fatta(
        'a2',
        'Caldaia',
        DateTime(2026, 10, 31, 23, 59),
        desc: 'Manutenzione attività annuale',
      ),
    ),
    VoceSpesa(pagata('s3', 'Affitto', DateTime(2025, 12, 31))),
  ];

  List<String> ids(FiltriStorico f) => filtraStorico(voci, f, oggi: oggi)
      .map(
        (v) => switch (v) {
          VoceSpesa(:final spesa) => spesa.id,
          VoceAttivita(:final attivita) => attivita.id,
        },
      )
      .toList();

  test('senza filtri: tutte, dalla più recente', () {
    expect(ids(const FiltriStorico()), ['s1', 'a1', 'a2', 's2', 's3']);
  });

  test('la ricerca ignora maiuscole, accenti e spazi', () {
    expect(ids(const FiltriStorico(testo: '  RUBINETTO ')), ['a1']);
    expect(ids(const FiltriStorico(testo: 'attivita')), ['a2']);
  });

  test('tutte le parole devono esserci, anche nelle note', () {
    expect(ids(const FiltriStorico(testo: 'idraulico fattura')), ['s1']);
    expect(ids(const FiltriStorico(testo: 'idraulico caldaia')), isEmpty);
  });

  test('filtro per tipo', () {
    expect(ids(const FiltriStorico(tipi: {TipoVoce.attivita})), ['a1', 'a2']);
    expect(ids(const FiltriStorico(tipi: {TipoVoce.spesa})), [
      's1',
      's2',
      's3',
    ]);
  });

  test('la categoria lascia solo le spese di quella categoria', () {
    expect(ids(const FiltriStorico(categorie: {CategoriaSpesa.luce})), ['s2']);
    expect(
      ids(
        const FiltriStorico(
          categorie: {CategoriaSpesa.luce},
          tipi: {TipoVoce.attivita},
        ),
      ),
      isEmpty,
    );
  });

  test('periodi', () {
    expect(ids(const FiltriStorico(periodo: PeriodoStorico.questoMese)), [
      's1',
      'a1',
    ]);
    expect(ids(const FiltriStorico(periodo: PeriodoStorico.ultimi3Mesi)), [
      's1',
      'a1',
      'a2',
      's2',
    ]);
    expect(ids(const FiltriStorico(periodo: PeriodoStorico.questAnno)), [
      's1',
      'a1',
      'a2',
      's2',
    ]);
  });

  test('il primo giorno del mese è incluso in "Questo mese"', () {
    final primo = [VoceSpesa(pagata('p', 'P', DateTime(2026, 11, 1)))];
    expect(
      filtraStorico(
        primo,
        const FiltriStorico(periodo: PeriodoStorico.questoMese),
        oggi: oggi,
      ),
      hasLength(1),
    );
  });

  test('normalizzaTesto', () {
    expect(normalizzaTesto('  Attività   Fatta '), 'attivita fatta');
  });

  test('FiltriStorico.attivi', () {
    expect(const FiltriStorico().attivi, isFalse);
    expect(const FiltriStorico(testo: ' ').attivi, isFalse);
    expect(
      const FiltriStorico(periodo: PeriodoStorico.questAnno).attivi,
      isTrue,
    );
  });
}
