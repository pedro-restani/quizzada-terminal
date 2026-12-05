import 'jogador.dart';

class Ranking {
  /// Monta e exibe o ranking geral com a pontuação final do jogador.
  static void mostrar({
    required List<Jogador> jogadores,
    required List<String> jogadoresQueSairam,
    required Jogador jogadorPrincipal,
  }) {
    final ranking = jogadores.toList();

    // Exclui desistentes antes de incluir o jogador, que pode ter o mesmo nome.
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
