/// Una casa (tabella `homes`).
class Home {
  const Home({
    required this.id,
    required this.nome,
    required this.codiceInvito,
  });

  factory Home.fromJson(Map<String, dynamic> json) {
    return Home(
      id: json['id'] as String,
      nome: json['nome'] as String,
      codiceInvito: json['codice_invito'] as String,
    );
  }

  final String id;
  final String nome;

  /// Il codice di 8 caratteri da dare a chi vuole entrare nella casa.
  final String codiceInvito;
}
