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
  final servico = FakeQuizService();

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

  final jogadores = <Jogador>[Jogador(nome: nome)];

  // Simulando entrada de outros jogadores na partida
  print('\nSala aberta. Esperando os outros jogadores...');

  await for (final nomeJogador in servico.jogadoresEntrando()) {
    jogadores.add(Jogador(nome: nomeJogador));

    print('$nomeJogador entrou (${jogadores.length} na sala)');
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

  ranking.add(jogadores.first);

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
    jogadores: jogadores,
    perguntas: perguntasEmbaralhadas,
  );

  // Gerenciando a interface da partida
  for (
    int indicePergunta = 0;
    indicePergunta < partida.perguntas.length;
    indicePergunta++
  ) {
    Pergunta pergunta = partida.perguntas[indicePergunta];

    int indiceJogador = indicePergunta % partida.jogadores.length;
    Jogador jogadorAtual = partida.jogadores[indiceJogador];

    print("\n=== Vez de ${jogadorAtual.nome} ===");

    partida.apresentarPergunta(pergunta, indicePergunta + 1);

    // Validando as respostas de cada pergunta
    bool respostaValida = false;

    while (!respostaValida) {
      try {
        int? indiceResposta = partida.validarEntrada();

        if (indiceResposta == null) {
          print("\nEntrada encerrada. Partida cancelada.");
          return;
        }

        partida.verificarResposta(jogadorAtual, pergunta, indiceResposta);
        respostaValida = true;
      } on RespostaInvalidaException catch (e) {
        print(e);
      }
    }
  }

  print("");

  // Mostrando o placar final
  partida.mostrarPlacar();

  // Mostrando o ranking
  ranking.sort((a, b) => b.pontos.compareTo(a.pontos));
  print('\n=== Ranking Geral ===');
  for (int i = 0; i < ranking.length; i++) {
    final jogador = ranking[i];
    String identificacao = '';
    if (jogador.nome == jogadores.first.nome) {
      identificacao = ' (você)';
    }
    print('${i + 1}º ${jogador.nome}: ${jogador.pontos} pontos$identificacao');
  }
}
