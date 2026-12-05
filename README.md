# Quizzada Terminal

O **Quizzada Terminal** é um jogo de perguntas e respostas desenvolvido em **Dart**, executado diretamente pelo terminal. O jogo usa um servidor simulado para carregar as perguntas e o ranking e emitir os eventos da sala de espera.

O projeto foi desenvolvido como parte da capacitação da **Asimov Jr.** para aplicar conceitos fundamentais da linguagem Dart.

## Requisitos e execução

Para executar o projeto, é necessário ter o **Dart SDK** instalado, em uma versão compatível com `^3.13.7`.

**1. Clone o repositório:**

```bash
git clone https://github.com/pedro-restani/quizzada-terminal.git
```

**2. Acesse a pasta do projeto:**

```bash
cd quizzada-terminal
```

**3. Instale as dependências:**

```bash
dart pub get
```

**4. Execute o jogo:**

```bash
dart run
```

## Como jogar

Ao iniciar o programa, siga estas etapas:

1. Escolha o servidor normal (`1`) ou lento (`2`).
2. Informe seu nome e acompanhe as entradas e saídas na sala de espera.
3. Aguarde o carregamento das perguntas e do ranking.
4. Escolha uma das opções de dificuldade:
   - `1` — Somente perguntas fáceis.
   - `2` — Somente perguntas difíceis.
   - `3` — Todas as dificuldades.
5. Responda às perguntas digitando uma alternativa de `A` a `D`.
6. Consulte o placar individual e o ranking geral ao final da partida.

As respostas aceitam letras maiúsculas ou minúsculas, além de espaços antes ou depois da letra. Entradas inválidas são rejeitadas e solicitadas novamente.

## Demonstração em vídeo

[Assistir à demonstração do Quizzada Terminal](https://drive.google.com/drive/folders/1T8QTS04-oGFitrMNZqn-J0l79IXR8Jft?usp=drive_link)

## Funcionalidades e pontuação

Antes da partida, o servidor simulado anuncia as entradas e saídas de participantes na sala de espera. Quem sai é removido da contagem da sala e fica fora do ranking final.

As perguntas e o ranking são carregados em paralelo, e o programa informa o tempo de carregamento. A opção de servidor lento utiliza atrasos maiores nessa busca e nos eventos da sala.

O servidor simula uma falha na primeira tentativa por padrão. Quando isso acontece, o programa apresenta uma mensagem de erro e tenta novamente, permitindo até três tentativas de carregamento. Se todas falharem, informa a indisponibilidade e encerra sem lançar uma exceção não tratada.

Para testar o encerramento após três falhas, altere temporariamente o parâmetro `falhasAntesDeResponder` para `5` na instanciação do servidor em `lib/quiz_terminal.dart`. Execute o programa e selecione o servidor normal. Após verificar o comportamento, restaure o valor original para `1`.

O jogo tem perguntas de múltipla escolha em três níveis de dificuldade. O jogador pode escolher apenas as fáceis, apenas as difíceis ou todas as dificuldades. As alternativas de cada pergunta são embaralhadas, e o jogo preserva a identificação da resposta correta.

Cada resposta correta acrescenta pontos conforme a dificuldade da pergunta:

| Dificuldade | Pontuação |
|-------------|-----------|
| Fácil | 10 pontos |
| Média | 20 pontos |
| Difícil | 30 pontos |

Se o jogador errar, o programa informa a alternativa correta e a pontuação permanece a mesma.

Ao final da partida, o placar individual exibe a pontuação obtida, o total possível para as perguntas selecionadas e a quantidade de acertos. Em seguida, o ranking geral inclui o jogador atual, identifica-o com `(você)` e lista os participantes em ordem decrescente de pontuação.

## Estrutura do projeto

Os principais arquivos do projeto estão organizados da seguinte forma:

```text
quizzada-terminal/
├── bin/
│   └── quizzada_terminal.dart
├── lib/
│   ├── data/
│   │   ├── dados_quiz.dart
│   │   ├── fake_lento_quiz_service.dart
│   │   ├── fake_quiz_service.dart
│   │   ├── quiz_service.dart
│   │   └── servidor_indisponivel_exception.dart
│   ├── dificuldade.dart
│   ├── jogador.dart
│   ├── partida.dart
│   ├── pergunta.dart
│   ├── quiz_terminal.dart
│   ├── ranking.dart
│   ├── resposta_invalida_exception.dart
│   └── sala.dart
├── analysis_options.yaml
├── pubspec.yaml
└── README.md
```

### Responsabilidades dos arquivos

- `bin/quizzada_terminal.dart` inicia o jogo com `QuizTerminal.executar()`.
- `lib/quiz_terminal.dart` lê as opções de configuração e coordena a sessão do quiz.
- `lib/sala.dart` acompanha os eventos da sala de espera e registra quem saiu.
- `lib/partida.dart` prepara as perguntas, conduz a rodada de respostas e exibe o placar individual.
- `lib/pergunta.dart`, `lib/jogador.dart` e `lib/dificuldade.dart` representam as perguntas, os jogadores e as regras de pontuação por dificuldade.
- `lib/ranking.dart` monta, ordena e exibe o ranking geral.
- `lib/resposta_invalida_exception.dart` define a exceção usada na validação das respostas.
- `lib/data/` reúne o contrato `QuizService`, os dois servidores simulados, a exceção de indisponibilidade e o carregamento dos dados em `DadosQuiz`.

## Verificação do código

Para executar a análise estática do projeto:

```bash
dart analyze
```

Para formatar os arquivos Dart:

```bash
dart format .
```

---

Projeto desenvolvido para a capacitação da **Asimov Jr.**
