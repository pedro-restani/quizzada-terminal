import 'fake_quiz_service.dart';

class FakeLentoQuizService extends FakeQuizService {
  FakeLentoQuizService({super.falhasAntesDeResponder = 0});

  @override
  Future<List<Map<String, dynamic>>> buscarPerguntas() async {
    await Future.delayed(Duration(seconds: 3));
    return super.buscarPerguntas();
  }

  @override
  Future<List<Map<String, dynamic>>> buscarRanking() async {
    await Future.delayed(Duration(seconds: 3));
    return super.buscarRanking();
  }

  @override
  Stream<String> jogadoresEntrando() async* {
    await for (final evento in super.jogadoresEntrando()) {
      await Future.delayed(Duration(seconds: 1));
      yield evento;
    }
  }
}
