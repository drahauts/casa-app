import 'package:casa/profile/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Profile.fromJson legge i campi senza foto', () {
    final p = Profile.fromJson({
      'id': 'u1',
      'nome': 'Danila',
      'foto_path': null,
    });

    expect(p.id, 'u1');
    expect(p.nome, 'Danila');
    expect(p.fotoPath, isNull);
  });

  test('Profile.fromJson legge il percorso della foto', () {
    final p = Profile.fromJson({
      'id': 'u1',
      'nome': 'Danila',
      'foto_path': 'u1/avatar.jpg',
      'creato_il': '2026-11-27T10:00:00Z',
    });

    expect(p.fotoPath, 'u1/avatar.jpg');
  });
}
