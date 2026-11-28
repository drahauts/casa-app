import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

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

/// "novembre"
String formattaMese(DateTime data) => DateFormat('MMMM', _lingua).format(data);

/// Legge un importo scritto all'italiana ("1.083,90", "12,5 €").
/// Restituisce null se il testo è vuoto o non è un numero.
num? leggiImporto(String testo) {
  final pulito = testo
      .replaceAll('€', '')
      .replaceAll(RegExp(r'\s'), '')
      .replaceAll('.', '')
      .replaceAll(',', '.');
  if (pulito.isEmpty) return null;
  return num.tryParse(pulito);
}

/// "1 spesa", "4 spese": il numero con la parola al singolare o al plurale.
String plurale(int n, String singolare, String plurale) =>
    '$n ${n == 1 ? singolare : plurale}';
