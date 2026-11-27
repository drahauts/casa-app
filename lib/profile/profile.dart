/// Il profilo di una persona (tabella `profiles`).
class Profile {
  const Profile({required this.id, required this.nome, this.fotoPath});

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      nome: json['nome'] as String,
      fotoPath: json['foto_path'] as String?,
    );
  }

  final String id;
  final String nome;

  /// Percorso della foto nel bucket `avatars`, per esempio `<id>/avatar.jpg`.
  final String? fotoPath;
}
