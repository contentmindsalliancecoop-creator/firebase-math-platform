import 'package:flutter/material.dart';
import '../../../models/class_data.dart';
import '../../../services/progress_service.dart';
import 'quiz_results_screen.dart';

class StudentQuizScreen extends StatefulWidget {
  final Level level;
  const StudentQuizScreen({super.key, required this.level});

  @override
  State<StudentQuizScreen> createState() => _StudentQuizScreenState();
}

class _StudentQuizScreenState extends State<StudentQuizScreen> {
  final ProgressService _progressService = ProgressService();
  late final List<dynamic> _questions;
  late final DateTime _startTime;
  int _currentQuestionIndex = 0;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _questions = widget.level.content['questions'] ?? [];
    _startTime = DateTime.now();
  }

  // --- FUNCIÓN _answerQuestion() CORREGIDA DEFINITIVAMENTE ---
  void _answerQuestion(int selectedOptionIndex) {
    final question = _questions[_currentQuestionIndex];
    
    // 1. Leemos la clave correcta de la base de datos: "correctAnswer"
    final dynamic correctAnswerDynamic = question['correctAnswer'];
    
    // 2. Nos aseguramos de que sea un número (int)
    final int? correctAnswer = int.tryParse(correctAnswerDynamic.toString());

    // 3. Comparamos la opción seleccionada (que es 0-index) con la respuesta correcta
    //    restando 1 (porque "correctAnswer" es 1-index, ej: 1, 2, 3...)
    if (correctAnswer != null && selectedOptionIndex == (correctAnswer - 1)) {
      setState(() => _score++);
    }

    // El resto de la lógica no cambia
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() => _currentQuestionIndex++);
    } else {
      _endQuiz();
    }
  }
  
  void _endQuiz() {
    final duration = DateTime.now().difference(_startTime);

    final saveFuture = _progressService.saveQuizResult(
      levelId: widget.level.id,
      score: _score,
      totalQuestions: _questions.length,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => QuizResultsScreen(
          level: widget.level,
          score: _score,
          totalQuestions: _questions.length,
          duration: duration,
          saveFuture: saveFuture,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.level.title)),
        body: const Center(child: Text('Este nivel aún no tiene preguntas.')),
      );
    }
    
    final currentQuestion = _questions[_currentQuestionIndex];
    final imageUrl = currentQuestion['imageUrl']; // Corregido de 'image_url' a 'imageUrl' para coincidir con el JS
    final List<String> options = List<String>.from(currentQuestion['options'] ?? []);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.level.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(value: (_currentQuestionIndex + 1) / _questions.length),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Pregunta ${_currentQuestionIndex + 1}/${_questions.length}', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 20),
            if (imageUrl != null && imageUrl.isNotEmpty)
              Center(
                child: Image.network(
                  imageUrl,
                  height: 150,
                  loadingBuilder: (context, child, progress) {
                    return progress == null ? child : const CircularProgressIndicator();
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.image_not_supported, size: 50, color: Colors.grey);
                  },
                ),
              ),
            const SizedBox(height: 20),
            Text(currentQuestion['text'] ?? '', style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center,),
            const Spacer(),
            ...List.generate(options.length, (index) => Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: ElevatedButton(
                onPressed: () => _answerQuestion(index),
                child: Text(options[index]),
              ),
            )),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}