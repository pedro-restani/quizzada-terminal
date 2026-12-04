import 'dart:io';

import 'package:quizzada_terminal/dificuldade.dart';
import 'package:quizzada_terminal/jogador.dart';
import 'package:quizzada_terminal/partida.dart';
import 'package:quizzada_terminal/pergunta.dart';
import 'package:quizzada_terminal/resposta_invalida_exception.dart';
import 'package:quizzada_terminal/data/fake_quiz_service.dart';
import 'package:quizzada_terminal/data/servidor_indisponivel_exception.dart';

Future<void> main() async {
  // Criando o servidor fictício
  final servico = FakeQuizService(falhasAntesDeResponder: 1);

  // Coletando o nome do jogador principal
  String nome = '';

  while (nome.isEmpty) {
    stdout.write('Seu nome: ');
    String? entrada = stdin.readLineSync();

    if (entrada == null) {
      print('\nEntrada encerrada. Partida cancelada.');
      return;
    }

    nome = entrada.trim();

    if (nome.isEmpty) {
      print('O nome não pode estar vazio. Tente novamente.');
    }
  }

  final jogadorPrincipal = Jogador(nome: nome);

  // Simulando entrada de outros jogadores na partida
  print('\nSala aberta. Esperando os outros jogadores...');

  int totalJogadores = 1;

  List<String> jogadoresQueSairam = [];

  await for (final evento in servico.jogadoresEntrando()) {
    if (evento.startsWith('-')) {
      totalJogadores--;
      String nomeJogador = evento.substring(1);
      jogadoresQueSairam.add(nomeJogador);
      print('${evento.substring(1)} saiu ($totalJogadores na sala)');
    } else {
      totalJogadores++;
      print('$evento entrou ($totalJogadores na sala)');
    }
  }

  // Obtendo as perguntas e o ranking por meio do servidor fictício
  List<Map<String, dynamic>>? dadosPerguntas;
  List<Map<String, dynamic>>? dadosRanking;
  final cronometro = Stopwatch();

  for (int tentativa = 1; tentativa <= 3; tentativa++) {
    cronometro.reset();
    cronometro.start();

    try {
      print('Carregando perguntas e ranking... (tentativa $tentativa)');
      final resultados = await Future.wait([
        servico.buscarPerguntas(),
        servico.buscarRanking(),
      ]);
      cronometro.stop();
      dadosPerguntas = resultados[0];
      dadosRanking = resultados[1];
      print('Carregado em ${cronometro.elapsed.inSeconds} segundos');
      break;
    } on ServidorIndisponivelException catch (e) {
      cronometro.stop();
      print('Erro: $e');
    }
  }

  if (dadosPerguntas == null || dadosRanking == null) {
    print('Não foi possível carregar as perguntas. Encerrando jogo.');
    return;
  }

  final perguntas = dadosPerguntas.map(Pergunta.fromMap).toList();
  final ranking = dadosRanking.map(Jogador.fromMap).toList();

  ranking.removeWhere((jogador) => jogadoresQueSairam.contains(jogador.nome));
  ranking.add(jogadorPrincipal);

  // Coletando o nível de dificuldade selecionado
  int? opcaoDificuldade;

  print("\n=== Dificuldade ===");
  print("1) Somente perguntas fáceis");
  print("2) Somente perguntas difíceis");
  print("3) Sem preferência de dificuldade");

  while (opcaoDificuldade == null) {
    stdout.write("Escolha uma opção: ");
    String? entrada = stdin.readLineSync();

    if (entrada == null) {
      print("\nEntrada encerrada. Partida cancelada.");
      return;
    }

    String resposta = entrada.trim();

    if (resposta == '1') {
      opcaoDificuldade = 1;
    } else if (resposta == '2') {
      opcaoDificuldade = 2;
    } else if (resposta == '3') {
      opcaoDificuldade = 3;
    } else {
      print("Opção inválida. Escolha 1, 2 ou 3.");
    }
  }

  print('');

  // Filtrando as perguntas com base no nível de dificuldade escolhido
  final perguntasFiltradas = perguntas.where((pergunta) {
    return switch (opcaoDificuldade) {
      1 => pergunta.dificuldade == Dificuldade.facil,
      2 => pergunta.dificuldade == Dificuldade.dificil,
      3 => true,
      _ => false,
    };
  }).toList();

  // Embaralhando as alternativas de cada pergunta
  final perguntasEmbaralhadas = perguntasFiltradas
      .map((pergunta) => pergunta.embaralharAlternativas())
      .toList();

  // Criando a partida
  final partida = Partida(
    jogador: jogadorPrincipal,
    perguntas: perguntasEmbaralhadas,
  );

  // Gerenciando a interface da partida
  for (
    int indicePergunta = 0;
    indicePergunta < partida.perguntas.length;
    indicePergunta++
  ) {
    Pergunta pergunta = partida.perguntas[indicePergunta];

    partida.apresentarPergunta(pergunta, indicePergunta + 1);

    final cronometroResposta = Stopwatch();
    cronometroResposta.start();

    // Validando as respostas de cada pergunta
    bool respostaValida = false;
    bool tempoEsgotado = false;

    while (!respostaValida && !tempoEsgotado) {
      try {
        int? indiceResposta = partida.validarEntrada();

        if (indiceResposta == null) {
          print("\nEntrada encerrada. Partida cancelada.");
          return;
        }

        if (cronometroResposta.elapsed > const Duration(seconds: 15)) {
          tempoEsgotado = true;
          print('Tempo esgotado! Você não pontuou nessa pergunta.');
          continue;
        }

        partida.verificarResposta(pergunta, indiceResposta);
        respostaValida = true;
      } on RespostaInvalidaException catch (e) {
        if (cronometroResposta.elapsed > const Duration(seconds: 15)) {
          tempoEsgotado = true;
          print('Tempo esgotado! Você não pontuou nessa pergunta.');
        } else {
          print(e);
        }
      }
    }

    cronometroResposta.stop();
  }

  // Mostrando o placar final
  partida.mostrarPlacar();

  // Mostrando o ranking geral
  ranking.sort((a, b) => b.pontos.compareTo(a.pontos));
  print('\n=== Ranking Geral ===');
  for (int i = 0; i < ranking.length; i++) {
    final jogador = ranking[i];
    String identificacao = '';
    if (identical(jogador, jogadorPrincipal)) {
      identificacao = ' (você)';
    }
    print('${i + 1}º ${jogador.nome}: ${jogador.pontos} pontos$identificacao');
  }
}
