import 'dart:io';

import 'jogador.dart';
import 'pergunta.dart';
import 'resposta_invalida_exception.dart';
import 'dificuldade.dart';

class Partida {
  final Jogador jogador;
  final List<Pergunta> perguntas;
  static const List<String> itens = ['A', 'B', 'C', 'D'];

  // Construtor padrão
  Partida({required this.jogador, required this.perguntas});

  // Método que filtra as perguntas com base no nível de dificuldade escolhido e embaralha as alternativas de cada uma
  static List<Pergunta> prepararPerguntas(
    List<Pergunta> perguntas,
    int opcaoDificuldade,
  ) {
    final perguntasFiltradas = perguntas.where((pergunta) {
      return switch (opcaoDificuldade) {
        1 => pergunta.dificuldade == Dificuldade.facil,
        2 => pergunta.dificuldade == Dificuldade.dificil,
        3 => true,
        _ => false,
      };
    }).toList();

    return perguntasFiltradas
        .map((pergunta) => pergunta.embaralharAlternativas())
        .toList();
  }

  // Método que gera a interface de cada pergunta
  void apresentarPergunta(Pergunta pergunta, int numero) {
    print(
      "Pergunta $numero/${perguntas.length} (${pergunta.dificuldade.name}, ${pergunta.dificuldade.pontos} pts)",
    );

    print(pergunta.texto);

    for (int i = 0; i < pergunta.alternativas.length; i++) {
      print("\t${itens[i]}) ${pergunta.alternativas[i]}");
    }
  }

  // Método que valida a resposta para cada pergunta
  int? validarEntrada() {
    stdout.write('Sua resposta: ');
    String? resposta = stdin.readLineSync();

    if (resposta == null) {
      return null;
    }

    String respostaFormatada = resposta.trim().toUpperCase();
    int indiceResposta = itens.indexOf(respostaFormatada);

    if (indiceResposta == -1) {
      throw RespostaInvalidaException(
        'Resposta inválida. Digite A, B, C ou D.',
      );
    }

    return indiceResposta;
  }

  // Método que verifica se a resposta escolhida é a correta
  void verificarResposta(Pergunta pergunta, int indiceResposta) {
    if (pergunta.indiceCorreto == indiceResposta) {
      jogador.pontos += pergunta.dificuldade.pontos;
      jogador.acertos++;
      print("Acertou! +${pergunta.dificuldade.pontos}");
    } else {
      print(
        "Resposta incorreta. Alternativa correta: ${itens[pergunta.indiceCorreto]}",
      );
    }
    print('');
  }

  // Método que gerencia a interface das perguntas
  bool jogar() {
    for (
      int indicePergunta = 0;
      indicePergunta < perguntas.length;
      indicePergunta++
    ) {
      Pergunta pergunta = perguntas[indicePergunta];

      apresentarPergunta(pergunta, indicePergunta + 1);

      // Validando as respostas de cada pergunta
      bool respostaValida = false;

      while (!respostaValida) {
        try {
          int? indiceResposta = validarEntrada();

          if (indiceResposta == null) {
            print("\nEntrada encerrada. Partida cancelada.");
            return false;
          }

          verificarResposta(pergunta, indiceResposta);
          respostaValida = true;
        } on RespostaInvalidaException catch (e) {
          print(e);
        }
      }
    }
    return true;
  }

  // Método que mostra o placar ao final da partida
  void mostrarPlacar() {
    print("=== Placar ===");

    int totalPontos = perguntas.fold(
      0,
      (total, pergunta) => total + pergunta.dificuldade.pontos,
    );

    print(
      "${jogador.nome}: "
      "${jogador.pontos}/$totalPontos pontos, "
      "${jogador.acertos}/${perguntas.length} acertos",
    );
  }
}
