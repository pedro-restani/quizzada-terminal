abstract class QuizService {
  Future<List<Map<String, dynamic>>> buscarPerguntas();
  Future<List<Map<String, dynamic>>> buscarRanking();
  Stream<String> jogadoresEntrando();
}
