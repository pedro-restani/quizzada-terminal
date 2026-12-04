class Jogador {
  final String nome;
  int pontos = 0;
  int acertos = 0;

  // Construtor padrão
  Jogador({required this.nome});

  factory Jogador.fromMap(Map<String, dynamic> mapa) {
    final jogador = Jogador(nome: mapa['nome'] as String);
    jogador.pontos = mapa['pontos'] as int;
    return jogador;
  }
}
