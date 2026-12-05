import 'jogador.dart';

class Ranking {
  // Método que monta e exibe o ranking geral após a partida.
  static void mostrar({
    required List<Jogador> jogadores,
    required List<String> jogadoresQueSairam,
    required Jogador jogadorPrincipal,
  }) {
    final ranking = jogadores.toList();

    ranking.removeWhere((jogador) => jogadoresQueSairam.contains(jogador.nome));
    ranking.add(jogadorPrincipal);
    ranking.sort((a, b) => b.pontos.compareTo(a.pontos));

    print('\n=== Ranking Geral ===');
    for (int i = 0; i < ranking.length; i++) {
      final jogador = ranking[i];
      String identificacao = '';

      if (identical(jogador, jogadorPrincipal)) {
        identificacao = ' (você)';
      }

      print(
        '${i + 1}º ${jogador.nome}: ${jogador.pontos} pontos$identificacao',
      );
    }
  }
}
