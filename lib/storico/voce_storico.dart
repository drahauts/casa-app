import '../attivita/attivita.dart';
import '../core/categoria_spesa.dart';
import '../spese/spesa.dart';

/// Una riga dello Storico (spec §7.5, punto 5): una spesa pagata oppure
/// un'attività fatta. Lo Storico non è una tabella: è questa lista.
sealed class VoceStorico {
  const VoceStorico();

  /// Quando è stata pagata o fatta.
  DateTime get quando;
  String get titolo;

  /// Il testo in cui cerca la ricerca, già normalizzato.
  String get testoCercabile;
}

final class VoceSpesa extends VoceStorico {
  const VoceSpesa(this.spesa);

  final Spesa spesa;

  @override
  DateTime get quando => spesa.pagataIl!;

  @override
  String get titolo => spesa.titolo;

  @override
  String get testoCercabile =>
      normalizzaTesto('${spesa.titolo} ${spesa.note ?? ''}');
}

final class VoceAttivita extends VoceStorico {
  const VoceAttivita(this.attivita);

  final Attivita attivita;

  @override
  DateTime get quando => attivita.fattaIl!;

  @override
  String get titolo => attivita.titolo;

  @override
  String get testoCercabile =>
      normalizzaTesto('${attivita.titolo} ${attivita.descrizione ?? ''}');
}

enum TipoVoce {
  spesa('Spese'),
  attivita('Attività');

  const TipoVoce(this.etichetta);

  final String etichetta;
}

enum PeriodoStorico {
  tutto('Tutto'),
  questoMese('Questo mese'),
  ultimi3Mesi('Ultimi 3 mesi'),
  questAnno("Quest'anno");

  const PeriodoStorico(this.etichetta);

  final String etichetta;

  /// Il primo istante incluso, oppure null per "Tutto". I periodi partono
  /// sempre dal giorno 1, come i gruppi per mese dello Storico.
  DateTime? inizio(DateTime oggi) => switch (this) {
    tutto => null,
    questoMese => DateTime(oggi.year, oggi.month),
    ultimi3Mesi => DateTime(oggi.year, oggi.month - 2),
    questAnno => DateTime(oggi.year),
  };
}

class FiltriStorico {
  const FiltriStorico({
    this.testo = '',
    this.tipi = const {},
    this.categorie = const {},
    this.periodo = PeriodoStorico.tutto,
  });

  final String testo;

  /// Vuoto = tutti i tipi.
  final Set<TipoVoce> tipi;

  /// Vuoto = nessun filtro. Se c'è, restano solo le spese di quelle
  /// categorie: le attività non hanno categoria.
  final Set<CategoriaSpesa> categorie;
  final PeriodoStorico periodo;

  bool get attivi =>
      testo.trim().isNotEmpty ||
      tipi.isNotEmpty ||
      categorie.isNotEmpty ||
      periodo != PeriodoStorico.tutto;

  FiltriStorico copyWith({
    String? testo,
    Set<TipoVoce>? tipi,
    Set<CategoriaSpesa>? categorie,
    PeriodoStorico? periodo,
  }) => FiltriStorico(
    testo: testo ?? this.testo,
    tipi: tipi ?? this.tipi,
    categorie: categorie ?? this.categorie,
    periodo: periodo ?? this.periodo,
  );
}

const _accenti = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', //
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', //
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', //
};

/// Minuscolo, senza accenti, con gli spazi compressi: "  Attività  Fatta "
/// → "attivita fatta". Così "attivita" trova "attività".
String normalizzaTesto(String testo) {
  final minuscolo = testo.toLowerCase();
  final buffer = StringBuffer();
  for (final carattere in minuscolo.split('')) {
    buffer.write(_accenti[carattere] ?? carattere);
  }
  return buffer.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}

/// Le voci che passano i [filtri], dalla più recente.
List<VoceStorico> filtraStorico(
  List<VoceStorico> voci,
  FiltriStorico filtri, {
  required DateTime oggi,
}) {
  final parole = normalizzaTesto(filtri.testo)
      .split(' ')
      .where((p) => p.isNotEmpty);
  final inizio = filtri.periodo.inizio(oggi);
  bool passa(VoceStorico voce) {
    final tipo = switch (voce) {
      VoceSpesa() => TipoVoce.spesa,
      VoceAttivita() => TipoVoce.attivita,
    };
    if (filtri.tipi.isNotEmpty && !filtri.tipi.contains(tipo)) return false;
    if (filtri.categorie.isNotEmpty) {
      if (voce is! VoceSpesa) return false;
      if (!filtri.categorie.contains(voce.spesa.categoria)) return false;
    }
    if (inizio != null && voce.quando.isBefore(inizio)) return false;
    final testo = voce.testoCercabile;
    return parole.every(testo.contains);
  }

  return voci.where(passa).toList()
    ..sort((a, b) => b.quando.compareTo(a.quando));
}
