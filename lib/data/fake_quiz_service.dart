import 'quiz_service.dart';
import 'servidor_indisponivel_exception.dart';

class FakeQuizService implements QuizService {
  final int falhasAntesDeResponder;
  int _tentativas = 0;

  FakeQuizService({this.falhasAntesDeResponder = 0});

  @override
  Future<List<Map<String, dynamic>>> buscarPerguntas() async {
    await Future.delayed(Duration(seconds: 2));
    _tentativas++;
    if (_tentativas <= falhasAntesDeResponder) {
      throw ServidorIndisponivelException('O servidor não respondeu.');
    }
    return [
      {
        'texto': 'Qual linguagem é usada no Flutter?',
        'alternativas': ['Java', 'Dart', 'Python', 'C++'],
        'indiceCorreto': 1,
        'dificuldade': 'facil',
      },
      {
        'texto': 'Qual comando envia commits ao GitHub?',
        'alternativas': ['git add', 'git init', 'git push', 'git status'],
        'indiceCorreto': 2,
        'dificuldade': 'facil',
      },
      {
        'texto': 'Qual comando verifica a versão instalada do Dart?',
        'alternativas': [
          'dart run',
          'dart --version',
          'dart analyze',
          'dart pub get',
        ],
        'indiceCorreto': 1,
        'dificuldade': 'facil',
      },
      {
        'texto': 'Qual comando do Git registra alterações no histórico local?',
        'alternativas': ['git push', 'git status', 'git commit', 'git clone'],
        'indiceCorreto': 2,
        'dificuldade': 'facil',
      },
      {
        'texto': 'Qual símbolo encerra a maioria das instruções em Dart?',
        'alternativas': [':', '.', ',', ';'],
        'indiceCorreto': 3,
        'dificuldade': 'facil',
      },
      {
        'texto': 'Qual palavra-chave define uma classe em Dart?',
        'alternativas': ['object', 'class', 'new', 'void'],
        'indiceCorreto': 1,
        'dificuldade': 'media',
      },
      {
        'texto': 'Qual método transforma os elementos de uma lista?',
        'alternativas': ['where()', 'sort()', 'fold()', 'map()'],
        'indiceCorreto': 3,
        'dificuldade': 'media',
      },
      {
        'texto': 'Qual palavra-chave declara uma variável que só pode receber um valor uma vez em Dart?',
        'alternativas': ['var', 'late', 'final', 'dynamic'],
        'indiceCorreto': 2,
        'dificuldade': 'media',
      },
      {
        'texto': 'Qual método retorna apenas os elementos de uma lista que satisfazem uma condição?',
        'alternativas': ['map()', 'where()', 'add()', 'shuffle()'],
        'indiceCorreto': 1,
        'dificuldade': 'media',
      },
      {
        'texto': 'Qual operador fornece um valor padrão quando uma expressão é nula?',
        'alternativas': ['??', '&&', '!=', '=>'],
        'indiceCorreto': 0,
        'dificuldade': 'media',
      },
      {
        'texto': 'Qual palavra-chave lança uma exceção?',
        'alternativas': ['catch', 'throw', 'try', 'on'],
        'indiceCorreto': 1,
        'dificuldade': 'dificil',
      },
      {
        'texto': 'Qual tipo de construtor pode retornar uma instância existente em Dart?',
        'alternativas': ['const', 'factory', 'super', 'late'],
        'indiceCorreto': 1,
        'dificuldade': 'dificil',
      },
      {
        'texto': 'Qual método acumula os elementos de uma coleção em um único resultado?',
        'alternativas': ['where()', 'map()', 'fold()', 'toList()'],
        'indiceCorreto': 2,
        'dificuldade': 'dificil',
      },
      {
        'texto': 'Qual recurso do Dart permite verificar padrões em uma expressão switch?',
        'alternativas': ['Patterns', 'Imports', 'Mixins', 'Futures'],
        'indiceCorreto': 0,
        'dificuldade': 'dificil',
      },
      {
        'texto': 'Qual palavra-chave relança uma exceção capturada preservando seu rastreamento original?',
        'alternativas': ['throw', 'return', 'assert', 'rethrow'],
        'indiceCorreto': 3,
        'dificuldade': 'dificil',
      },
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> buscarRanking() async {
    await Future.delayed(Duration(seconds: 3));
    return [
      {'nome': 'Bia', 'pontos': 90},
      {'nome': 'Caio', 'pontos': 60},
      {'nome': 'Duda', 'pontos': 30},
    ];
  }

  @override
  Stream<String> jogadoresEntrando() async* {
    final nomes = ['Bia', 'Caio', 'Duda', '-Caio'];
    for (final nome in nomes) {
      await Future.delayed(Duration(seconds: 1));
      yield nome;
    }
  }
}
