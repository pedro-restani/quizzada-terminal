class Sala {
  /// Acompanha a sala até o stream terminar e retorna os nomes de quem saiu.
  Future<List<String>> aguardarJogadores(Stream<String> eventos) async {
    print('\nSala aberta. Esperando os outros jogadores...');

    int totalJogadores = 1;

    List<String> jogadoresQueSairam = [];

    await for (final evento in eventos) {
      if (evento.startsWith('-')) {
        totalJogadores--;
        String nomeJogador = evento.substring(1);
        jogadoresQueSairam.add(nomeJogador);
        print('$nomeJogador saiu ($totalJogadores na sala)');
      } else {
        totalJogadores++;
        print('$evento entrou ($totalJogadores na sala)');
      }
    }
    return jogadoresQueSairam;
  }
}
