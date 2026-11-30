import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// Quota massima di pixel diversi tollerata nei test golden (3%).
///
/// Il rendering del testo e delle ombre cambia leggermente tra Windows
/// (dove generiamo i PNG) e Linux (la CI): senza tolleranza i test
/// fallirebbero per differenze invisibili a occhio nudo.
const double _quotaTollerata = 0.03;

/// Flutter esegue questa funzione prima dei test di ogni file in `test/`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final originale = goldenFileComparator;
  if (originale is LocalFileComparator) {
    // Il comparatore lavora sui file nella cartella del test. Gli diamo un
    // finto file di test nella stessa cartella: la cartella resta uguale.
    goldenFileComparator = _ComparatoreTollerante(
      originale.basedir.resolve('_.dart'),
    );
  }
  await testMain();
}

/// Confronta i golden come fa Flutter, ma accetta piccole differenze.
class _ComparatoreTollerante extends LocalFileComparator {
  _ComparatoreTollerante(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final risultato = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    final entroQuota = risultato.diffPercent <= _quotaTollerata;
    risultato.dispose();
    if (entroQuota) return true;
    // Oltre la quota usiamo il controllo standard, che fallisce con il dettaglio.
    return super.compare(imageBytes, golden);
  }
}
