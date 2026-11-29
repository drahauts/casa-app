import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../core/scadenze.dart';

String formattaScadenza(
  DateTime data,
  DateTime oggi, {
  bool pagamento = false,
}) {
  final giorni = giorniAllaScadenza(data, oggi);
  if (giorni < 0) {
    return pagamento
        ? 'Scaduta'
        : 'Scaduta da ${plurale(-giorni, 'giorno', 'giorni')}';
  }
  if (giorni == 0) return pagamento ? 'Scade oggi' : 'Oggi';
  if (giorni == 1) return 'Domani';
  return 'Tra $giorni giorni';
}

const _lingua = 'it_IT';

/// Carica i nomi italiani di mesi e giorni. Va chiamata una volta all'avvio
/// (in `main()` e nei `setUpAll` dei test), prima di formattare le date.
Future<void> preparaFormati() => initializeDateFormatting(_lingua);

final _euro = NumberFormat.currency(locale: _lingua, symbol: '€');

/// "1.083,90 €" oppure, se [stimato], "~84,00 €".
///
/// Tra il numero e "€" c'è lo spazio non separabile di `intl`, così
/// l'importo non va mai a capo a metà.
String formattaImporto(num euro, {bool stimato = false}) =>
    '${stimato ? '~' : ''}${_euro.format(euro)}';

/// "25 nov"
String formattaDataBreve(DateTime data) =>
    DateFormat('d MMM', _lingua).format(data);

/// "25 novembre 2026"
String formattaDataLunga(DateTime data) =>
    DateFormat('d MMMM y', _lingua).format(data);

String formattaOra(int minuti) {
  final ore = (minuti ~/ 60).toString().padLeft(2, '0');
  final resto = (minuti % 60).toString().padLeft(2, '0');
  return '$ore:$resto';
}

/// "novembre"
String formattaMese(DateTime data) => DateFormat('MMMM', _lingua).format(data);

/// "Novembre 2026": il titolo di un gruppo di spese.
String formattaMeseAnno(DateTime data) {
  final testo = DateFormat('MMMM y', _lingua).format(data);
  return testo[0].toUpperCase() + testo.substring(1);
}

/// Legge un importo scritto all'italiana ("1.083,90", "12,5 €").
/// Restituisce null se il testo è vuoto o non è un numero.
///
/// Alcune tastiere hanno solo il punto: senza virgola, un solo punto seguito
/// da 1 o 2 cifre ("84.50") è il separatore dei decimali, non delle migliaia.
num? leggiImporto(String testo) {
  var pulito = testo.replaceAll('€', '').replaceAll(RegExp(r'\s'), '');
  if (pulito.isEmpty) return null;
  final decimaliColPunto =
      !pulito.contains(',') && RegExp(r'^\d*\.\d{1,2}$').hasMatch(pulito);
  if (!decimaliColPunto) {
    pulito = pulito.replaceAll('.', '').replaceAll(',', '.');
  }
  return num.tryParse(pulito);
}

/// "1 spesa", "4 spese": il numero con la parola al singolare o al plurale.
String plurale(int n, String singolare, String plurale) =>
    '$n ${n == 1 ? singolare : plurale}';
