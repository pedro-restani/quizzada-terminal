import 'dart:io';

import 'package:quizzada_terminal/data/dados_quiz.dart';
import 'package:quizzada_terminal/data/quiz_service.dart';
import 'package:quizzada_terminal/jogador.dart';
import 'package:quizzada_terminal/partida.dart';
import 'package:quizzada_terminal/data/fake_quiz_service.dart';
import 'package:quizzada_terminal/data/fake_lento_quiz_service.dart';

Future<void> main() async {
  // Coletando o tipo de servidor
  int? opcaoServidor;

  print('=== Escolha do servidor ===');
  print('1) Servidor normal');
  print('2) Servidor lento');

  while (opcaoServidor == null) {
    stdout.write('Escolha uma opção: ');
    String? entrada = stdin.readLineSync();

    if (entrada == null) {
      print('\nEntrada encerrada. Partida cancelada.');
      return;
    }

    if (entrada.trim() == '1') {
      opcaoServidor = 1;
    } else if (entrada.trim() == '2') {
      opcaoServidor = 2;
    } else {
      print('Opção inválida. Escolha 1 ou 2.');
    }
  }
  print('');

  // Criando o servidor fictício
  final QuizService servidor;
  if (opcaoServidor == 1) {
    servidor = FakeQuizService(falhasAntesDeResponder: 1);
  } else {
    servidor = FakeLentoQuizService(falhasAntesDeResponder: 1);
  }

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

  await for (final evento in servidor.jogadoresEntrando()) {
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

  // Obtendo as perguntas e o ranking por meio do servidor fictício
  final dados = await DadosQuiz.carregar(servidor);

  if (dados == null) {
    print('Não foi possível carregar as perguntas. Encerrando o jogo.');
    return;
  }

  final perguntas = dados.perguntas;
  final ranking = dados.ranking;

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

  // Definindo as perguntas da partida
  final perguntasEmbaralhadas = Partida.prepararPerguntas(
    perguntas,
    opcaoDificuldade,
  );

  // Criando a partida
  final partida = Partida(
    jogador: jogadorPrincipal,
    perguntas: perguntasEmbaralhadas,
  );

  // Gerenciando a interface da partida
  if (!partida.jogar()) {
    return;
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
