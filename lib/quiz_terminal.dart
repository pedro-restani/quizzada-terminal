import 'dart:io';

import 'package:quizzada_terminal/data/dados_quiz.dart';
import 'package:quizzada_terminal/data/quiz_service.dart';
import 'package:quizzada_terminal/jogador.dart';
import 'package:quizzada_terminal/partida.dart';
import 'package:quizzada_terminal/data/fake_quiz_service.dart';
import 'package:quizzada_terminal/data/fake_lento_quiz_service.dart';
import 'package:quizzada_terminal/sala.dart';
import 'package:quizzada_terminal/ranking.dart';

class QuizTerminal {
  // Método que coleta a opção de servidor desejada
  int? _escolherServidor() {
    int? opcaoServidor;

    print('=== Escolha do servidor ===');
    print('1) Servidor normal');
    print('2) Servidor lento');

    while (opcaoServidor == null) {
      stdout.write('Escolha uma opção: ');
      String? entrada = stdin.readLineSync();

      if (entrada == null) {
        print('\nEntrada encerrada. Partida cancelada.');
        return null;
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
    return opcaoServidor;
  }

  // Método que coleta o nome do jogador principal
  String? _lerNome() {
    String nome = '';

    while (nome.isEmpty) {
      stdout.write('Seu nome: ');
      String? entrada = stdin.readLineSync();

      if (entrada == null) {
        print('\nEntrada encerrada. Partida cancelada.');
        return null;
      }

      nome = entrada.trim();

      if (nome.isEmpty) {
        print('O nome não pode estar vazio. Tente novamente.');
      }
    }

    return nome;
  }

  // Método que coleta o nível de dificuldade desejado
  int? _escolherDificuldade() {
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
        return null;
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
    return opcaoDificuldade;
  }

  Future<void> executar() async {
    // Coletando o tipo de servidor
    final opcaoServidor = _escolherServidor();
    if (opcaoServidor == null) {
      return;
    }

    // Criando o servidor fictício
    final QuizService servidor;
    if (opcaoServidor == 1) {
      servidor = FakeQuizService(falhasAntesDeResponder: 1);
    } else {
      servidor = FakeLentoQuizService(falhasAntesDeResponder: 1);
    }

    // Coletando o nome do jogador principal
    final nome = _lerNome();
    if (nome == null) {
      return;
    }

    final jogadorPrincipal = Jogador(nome: nome);

    // Monitorando a entrada/saída de outros jogadores na sala
    final sala = Sala();
    final jogadoresQueSairam = await sala.aguardarJogadores(
      servidor.jogadoresEntrando(),
    );

    // Obtendo dados do servidor fictício
    final dados = await DadosQuiz.carregar(servidor);

    if (dados == null) {
      print('Não foi possível carregar as perguntas. Encerrando o jogo.');
      return;
    }

    final perguntas = dados.perguntas;

    // Coletando o nível de dificuldade selecionado
    final opcaoDificuldade = _escolherDificuldade();
    if (opcaoDificuldade == null) {
      return;
    }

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
    Ranking.mostrar(
      jogadores: dados.ranking,
      jogadoresQueSairam: jogadoresQueSairam,
      jogadorPrincipal: jogadorPrincipal,
    );
  }
}
