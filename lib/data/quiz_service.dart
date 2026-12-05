abstract class QuizService {
  Future<List<Map<String, dynamic>>> buscarPerguntas();
  Future<List<Map<String, dynamic>>> buscarRanking();

  /// Emite um nome na entrada e um nome prefixado com `-` na saída.
  Stream<String> jogadoresEntrando();
}
