import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:superheroquiz/quiz_brain.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  // Instancia de la clase que contiene la lógica
  late final QuizLogic _quizLogic;

  @override
  void initState() {
    super.initState();
    // Inicializa la lógica del quiz, pasándole la función setState para notificar cambios de estado
    _quizLogic = QuizLogic(
      superheroes: getSuperheroes(),
      onStateUpdate: (updater) => setState(updater),
      showEndQuizDialog: _showEndQuizDialog,
    );
  }

  // Muestra un diálogo al final del quiz con la puntuación
  void _showEndQuizDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          // Se ha cambiado el título para incluir un ícono
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 30,
              ),
              const SizedBox(width: 10),
              const Text(
                'Quiz Terminado',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          // El contenido del diálogo ahora obtiene la puntuación de _quizLogic
          content: Text(
            'Has acertado ${_quizLogic.score} de ${_quizLogic.superheroes.length} preguntas.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: <Widget>[
            ElevatedButton(
              onPressed: () {
                _quizLogic.resetQuiz();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text(
                'Reiniciar',
                style: TextStyle(color: Colors.white),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                SystemNavigator.pop(animated: true);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                'Terminar',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  // Determina el color y el icono del botón de respuesta
  Color _getButtonColor(int index) {
    if (!_quizLogic.answerWasSelected) {
      List<Color> colors = [
        Colors.indigo,
        Colors.greenAccent,
        Colors.amber,
        Colors.red,
      ];
      return colors[index];
    } else {
      if (index == _quizLogic.correctAnswerIndex) {
        return Colors.green;
      } else if (index == _quizLogic.selectedAnswerIndex) {
        return Colors.red;
      } else {
        return Colors.grey;
      }
    }
  }

  IconData? _getButtonIcon(int index) {
    if (!_quizLogic.answerWasSelected) {
      return null;
    }
    if (index == _quizLogic.correctAnswerIndex) {
      return Icons.check;
    } else if (index == _quizLogic.selectedAnswerIndex) {
      return Icons.close;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final currentSuperhero =
        _quizLogic.superheroes[_quizLogic.currentQuestionIndex];

    return Scaffold(
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Título de la pregunta
              const Text(
                '¿Cómo se llama el superhéroe?',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Imagen del superhéroe
              ClipRRect(
                borderRadius: BorderRadius.circular(15.0),
                child: Image.asset(
                  currentSuperhero.imageUrl,
                  height: 250,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 20),

              // Opciones de respuesta en un GridView
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: currentSuperhero.options.length,
                  itemBuilder: (context, index) {
                    String option = currentSuperhero.options[index];
                    return ElevatedButton(
                      // El onPressed ahora solo llama a la función de lógica
                      onPressed: () => _quizLogic.checkAnswer(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getButtonColor(index),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            option,
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (_getButtonIcon(index) != null) ...[
                            const SizedBox(height: 8),
                            Icon(_getButtonIcon(index), color: Colors.white),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              // Muestra el progreso
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ..._quizLogic.questionResults.asMap().entries.map((entry) {
                    int index = entry.key;
                    bool? isCorrect = entry.value;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Row(
                        children: [
                          Text(
                            '${index + 1}: ',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Icon(
                            isCorrect == true
                                ? Icons.check_circle
                                : Icons.close,
                            color: isCorrect == true
                                ? Colors.green
                                : Colors.red,
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
