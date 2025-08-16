import 'package:flutter/material.dart';
import 'package:superheroquiz/models/question_model.dart';

// Retorna una lista de objetos Superhero con al menos 5 superhéroes
List<Superhero> getSuperheroes() {
  return [
    Superhero(
      name: 'Capitán América',
      imageUrl: 'assets/images/capitan.jpg',
      options: [
        'El Americano',
        'Capitán Americano',
        'Capitán América',
        'Sr Capitán',
      ],
      correctAnswerIndex: 2,
    ),
    Superhero(
      name: 'Spider-Man',
      imageUrl: 'assets/images/spider.jpeg',
      options: [
        'El Hombre Araña',
        'Spidermen',
        'Spider-Man',
        'Hombre Murciélago',
      ],
      correctAnswerIndex: 2,
    ),
    Superhero(
      name: 'Iron Man',
      imageUrl: 'assets/images/ironman.jpg',
      options: [
        'El Hombre de Hierro',
        'Iron Man',
        'Metal Man',
        'El Hombre de Metal',
      ],
      correctAnswerIndex: 1,
    ),
    Superhero(
      name: 'Thor',
      imageUrl: 'assets/images/thor.jpg',
      options: ['El Dios del Trueno', 'Loki', 'Thor', 'Odin'],
      correctAnswerIndex: 2,
    ),
    Superhero(
      name: 'Hulk',
      imageUrl: 'assets/images/hulk.jpg',
      options: ['El Gigante Verde', 'Hulk', 'Green Giant', 'Shrek'],
      correctAnswerIndex: 1,
    ),
  ];
}

// Esta es la clase que contiene la lógica del quiz.
class QuizLogic {
  // Inicializamos variables de estado
  final List<Superhero> superheroes;
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _answerWasSelected = false;
  int? _correctAnswerIndex;
  int? _selectedAnswerIndex;
  List<bool?> _questionResults = [];

  // Getters para acceder al estado desde home_page.dart
  int get currentQuestionIndex => _currentQuestionIndex;
  int get score => _score;
  bool get answerWasSelected => _answerWasSelected;
  int? get correctAnswerIndex => _correctAnswerIndex;
  int? get selectedAnswerIndex => _selectedAnswerIndex;
  List<bool?> get questionResults => _questionResults;

  // Callback para actualizar el estado en el widget de UI
  final Function(VoidCallback fn) onStateUpdate;
  final VoidCallback showEndQuizDialog;

  QuizLogic({
    required this.superheroes,
    required this.onStateUpdate,
    required this.showEndQuizDialog,
  });

  // Lógica para verificar la respuesta del usuario
  void checkAnswer(int selectedIndex) {
    if (_answerWasSelected) {
      return;
    }

    onStateUpdate(() {
      _answerWasSelected = true;
      _selectedAnswerIndex = selectedIndex;
      _correctAnswerIndex =
          superheroes[_currentQuestionIndex].correctAnswerIndex;
      bool isCorrect = selectedIndex == _correctAnswerIndex;
      _questionResults.add(isCorrect);
      if (isCorrect) {
        _score++;
      }
    });

    // Pasa automáticamente a la siguiente pregunta después de un pequeño retraso
    Future.delayed(const Duration(milliseconds: 1000), () {
      _nextQuestion();
    });
  }

  // Pasa a la siguiente pregunta o termina el quiz
  void _nextQuestion() {
    onStateUpdate(() {
      if (_currentQuestionIndex < superheroes.length - 1) {
        _currentQuestionIndex++;
        _answerWasSelected = false;
        _correctAnswerIndex = null;
        _selectedAnswerIndex = null;
      } else {
        showEndQuizDialog();
      }
    });
  }

  // Reinicia el quiz
  void resetQuiz() {
    onStateUpdate(() {
      _currentQuestionIndex = 0;
      _score = 0;
      _answerWasSelected = false;
      _correctAnswerIndex = null;
      _selectedAnswerIndex = null;
      _questionResults = [];
    });
  }
}
