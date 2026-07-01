import 'dart:math';
import 'package:flutter/material.dart';

enum LetterState { initial, correct, present, absent }

class TermoLogic {
  final List<String> _words = [
    'PATO', 'GANSO', 'CISNE', 'MARRECO', 'MANDARIM', 
    'PENAS', 'BICO', 'LAGO', 'GRASNAR', 'ANATIDAE', 'MERGULHAO', 
    'FAMILIA', 'COSMOPOLITA', 'QUACK', 'HONK', 'ANATIDEOS',
    'ANIMALIA', 'CHORDATA', 'AVES', 'ANSERIFORMES',
    'NADAR', 'ANDAR', 'VOAR', 'MIGRACAO', 'HERBIVORO',
    'MONOGAMICO', 'BUZINA', 'HAROLDO', 'HIKARI',
    'PALMIPEDE', 'PLUMAGEM', 'PENUGEM', 'OVIPARO', 'AQUATICO',
    'IMPERMEAVEL', 'UROPIGIAL', 'MERGANSO', 'TADORNA', 'IRERE',
    'PATINHO', 'FILHOTE', 'PANTANO', 'BREJO', 'NINHO', 'BANDO',
    'REVOADA', 'MERGULHO', 'BORRACHA', 'AMARELO',
  ];

  late String targetWord;
  late int wordLength;
  int currentAttempt = 0;
  final int maxAttempts = 6;
  late List<String> guesses;
  
  Map<String, LetterState> keyboardStates = {};

  TermoLogic() {
    startNewGame();
  }

  void startNewGame() {
    final random = Random();
    targetWord = _words[random.nextInt(_words.length)];
    wordLength = targetWord.length;
    currentAttempt = 0;
    guesses = List.generate(maxAttempts, (_) => "");
    keyboardStates.clear();
  }

  LetterState getLetterState(int attemptIndex, int letterIndex) {
    if (attemptIndex >= currentAttempt) return LetterState.initial;

    String guess = guesses[attemptIndex];
    if (letterIndex >= guess.length) return LetterState.initial;

    String letter = guess[letterIndex];

    if (targetWord[letterIndex] == letter) {
      return LetterState.correct;
    } else if (targetWord.contains(letter)) {
      return LetterState.present;
    } else {
      return LetterState.absent;
    }
  }

  //faz o enter ser o okay 
  void updateKeyboardStates() {
    if (currentAttempt == 0) return;
    String lastGuess = guesses[currentAttempt - 1];
    
    for (int i = 0; i < lastGuess.length; i++) {
      String letter = lastGuess[i];
      LetterState state = getLetterState(currentAttempt - 1, i);
      
      if (keyboardStates[letter] != LetterState.correct) {
        keyboardStates[letter] = state;
      }
    }
  }
  bool isValidWord(String word) { //palavras fora do glossario nao passara!
    return _words.contains(word);
  }

  //cores das letras
  Color getColorForState(LetterState state) {
    switch (state) {
      case LetterState.correct:
        return const Color(0xFF3AA394);
      case LetterState.present:
        return const Color(0xFFD3AD69);
      case LetterState.absent:
        return const Color(0xFF312A2C); 
      case LetterState.initial:
        return const Color(0xFF615458);
    }
  }
}