import '../jogador.dart';
import '../pergunta.dart';
import 'quiz_service.dart';
import 'servidor_indisponivel_exception.dart';

class DadosQuiz {
  final List<Pergunta> perguntas;
  final List<Jogador> ranking;

  DadosQuiz({required this.perguntas, required this.ranking});

  // Método que obtém os dados necessários para o quiz, provenientes do servidor fictício
  static Future<DadosQuiz?> carregar(QuizService servidor) async {
    final cronometro = Stopwatch();

    for (int tentativa = 1; tentativa <= 3; tentativa++) {
      cronometro.reset();
      cronometro.start();

      try {
        print('Carregando perguntas e ranking... (tentativa $tentativa)');
        final resultados = await Future.wait([
          servidor.buscarPerguntas(),
          servidor.buscarRanking(),
        ]);
        cronometro.stop();
        print('Carregado em ${cronometro.elapsed.inSeconds} segundos');
        final perguntas = resultados[0].map(Pergunta.fromMap).toList();
        final ranking = resultados[1].map(Jogador.fromMap).toList();
        return DadosQuiz(perguntas: perguntas, ranking: ranking);
      } on ServidorIndisponivelException catch (e) {
        cronometro.stop();
        print('Erro: $e');
      }
    }
    return null;
  }
}
