import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// I colori si scrivono solo nei file dei token: altrove si leggono dal tema.
const _fileDeiToken = {'lib/ui/colori.dart', 'lib/ui/categorie.dart'};

void main() {
  test('nessun Color(0x…) fuori dai file dei token', () {
    final colpevoli = <String>[];
    for (final entita in Directory('lib').listSync(recursive: true)) {
      if (entita is! File || !entita.path.endsWith('.dart')) continue;
      final percorso = entita.path.replaceAll(r'\', '/');
      if (_fileDeiToken.contains(percorso)) continue;
      if (entita.readAsStringSync().contains('Color(0x')) {
        colpevoli.add(percorso);
      }
    }
    expect(colpevoli, isEmpty, reason: 'Colori scritti a mano in: $colpevoli');
  });
}
