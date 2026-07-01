import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game_logic.dart';

void main() {
  runApp(const PatoTermoApp());
}

class PatoTermoApp extends StatelessWidget {
  const PatoTermoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pato Termo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF6E5C62),
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final TermoLogic _game = TermoLogic();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

void _onKeyPress(String key) {
    setState(() {
      String currentGuess = _game.guesses[_game.currentAttempt];

      if (key == 'BACKSPACE') {
        if (currentGuess.isNotEmpty) {
          _game.guesses[_game.currentAttempt] = currentGuess.substring(0, currentGuess.length - 1);
        }
      } else if (key == 'ENTER') {
        if (currentGuess.length == _game.wordLength) {
          if (!_game.isValidWord(currentGuess)) { //aqui verifica se a palavra esta no glossario
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Palavra não reconhecida no glossário de patos!', style: TextStyle(fontWeight: FontWeight.bold)),
                backgroundColor: Color(0xFFD3AD69), 
                duration: Duration(seconds: 2),
              ),
            );
            return;
          }

          if (_game.currentAttempt < _game.maxAttempts - 1) {
            _game.currentAttempt++;
            _game.updateKeyboardStates();
          } else {
            _game.currentAttempt++;
            _game.updateKeyboardStates();
            _showResultDialog(false);
          }
          if (currentGuess == _game.targetWord) {
            _showResultDialog(true);
          }
        }
      } else {
        if (currentGuess.length < _game.wordLength) {
          _game.guesses[_game.currentAttempt] += key;
        }
      }
    });
  }

  //funçao pra capturar o teclado
  void _onPhysicalKey(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.backspace) {
        _onKeyPress('BACKSPACE');
      } else if (event.logicalKey == LogicalKeyboardKey.enter) {
        _onKeyPress('ENTER');
      } else if (event.character != null && RegExp(r'^[a-zA-Z]$').hasMatch(event.character!)) {
        _onKeyPress(event.character!.toUpperCase());
      }
    }
  }

  void _showResultDialog(bool won) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF312A2C),
        title: Text(won ? 'Quack! Acertou!' : 'Quaack quaaack quaaack! Errou!', style: const TextStyle(color: Colors.white)),
        content: Text('A palavra era: ${_game.targetWord}', style: const TextStyle(color: Colors.white, fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _game.startNewGame();
              });
            },
            child: const Text('Jogar Novamente', style: TextStyle(color: Color(0xFF3AA394))),
          )
        ],
      ),
    );
  }

  void _showRulesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF312A2C), // Cor de fundo do pop-up
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Como Jogar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Descubra a palavra secreta relacionada SOMENTE ao MUNDO DOS PATOS. Você tem 6 tentativas!', 
                style: TextStyle(color: Colors.white, fontSize: 16)
              ),
              const SizedBox(height: 24),
              const Text('Exemplos:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
          
              _buildRuleRow('P', const Color(0xFF3AA394), 'A letra P faz parte da palavra e está na posição correta.'),
              const SizedBox(height: 12),

              _buildRuleRow('A', const Color(0xFFD3AD69), 'A letra A faz parte da palavra, mas em outra posição.'),
              const SizedBox(height: 12),

              _buildRuleRow('T', const Color(0xFF4C4347), 'A letra T não faz parte da palavra.'),
              
              const SizedBox(height: 24),
              const Text(
                'Dica: As palavras podem variar de 4 a 15 letras!', 
                style: TextStyle(color: Colors.white, fontStyle: FontStyle.italic)
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('QUACK! ENTENDI.', style: TextStyle(color: Color(0xFF3AA394), fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  //desenha as regras coloridas
  Widget _buildRuleRow(String letter, Color color, String explanation) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text(letter, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(explanation, style: const TextStyle(color: Colors.white, fontSize: 14)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KeyboardListener(
        focusNode: _focusNode,
        onKeyEvent: _onPhysicalKey,
        autofocus: true,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/fundo_pato.jpeg',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(
                color: const Color(0xFF6E5C62).withOpacity(0.85),
              ),
            ),
            //entralizando a div kkkkk
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 48), 
                        const Text(
                          'PATO TERMO',
                          style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white),
                        ),
                        IconButton(
                          icon: const Icon(Icons.help_outline, color: Colors.white, size: 28),
                          onPressed: () => _showRulesDialog(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: _buildGrid(),
                      ),
                    ),
                    _buildVirtualKeyboard(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

Widget _buildGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double availableWidth = constraints.maxWidth;
        double availableHeight = constraints.maxHeight;
        double widthBasedSize = (availableWidth - (_game.wordLength * 6)) / _game.wordLength;
        double heightBasedSize = (availableHeight - (_game.maxAttempts * 6)) / _game.maxAttempts;
        double squareSize = widthBasedSize < heightBasedSize ? widthBasedSize : heightBasedSize;
        if (squareSize > 60) squareSize = 60; 

        //responsividade extra
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_game.maxAttempts, (attempt) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_game.wordLength, (letterIndex) {
                    
                    String letter = "";
                    if (attempt < _game.maxAttempts && letterIndex < _game.guesses[attempt].length) {
                      letter = _game.guesses[attempt][letterIndex];
                    }

                    LetterState state = _game.getLetterState(attempt, letterIndex);

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3.0),
                      child: Container(
                        width: squareSize,
                        height: squareSize,
                        decoration: BoxDecoration(
                          color: _game.getColorForState(state),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Center(
                          child: Text(
                            letter,
                            style: TextStyle(
                              fontSize: squareSize * 0.5, 
                              fontWeight: FontWeight.bold, 
                              color: Colors.white
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        );
      }
    );
  }

  Widget _buildVirtualKeyboard() {
    return Column(
      children: [
        _buildKeyboardRow(['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P']),
        _buildKeyboardRow(['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', 'BACKSPACE']),
        _buildKeyboardRow(['Z', 'X', 'C', 'V', 'B', 'N', 'M', 'ENTER']),
      ],
    );
  }

  Widget _buildKeyboardRow(List<String> keys) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: keys.map((key) {
          bool isSpecial = key == 'ENTER' || key == 'BACKSPACE';
          
          //busca a cor da tecla baseada nas tentativas anteriores
          Color keyColor = const Color(0xFF4C4347); //cor primaria do teclado
          if (!isSpecial && _game.keyboardStates.containsKey(key)) {
            keyColor = _game.getColorForState(_game.keyboardStates[key]!);
          }

          return Flexible(
            flex: isSpecial ? 2 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.0),
              child: InkWell(
                onTap: () => _onKeyPress(key),
                child: Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: keyColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: isSpecial
                        ? (key == 'BACKSPACE' 
                            ? const Icon(Icons.backspace_outlined, color: Colors.white, size: 20)
                            : const Text('ENTER', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12)))
                        : Text(key, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}