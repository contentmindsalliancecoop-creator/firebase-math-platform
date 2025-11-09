import 'package:flutter/material.dart';
import '../../../models/class_data.dart';
import 'student_quiz_screen.dart';

class QuizResultsScreen extends StatelessWidget {
  final Level level;
  final int score;
  final int totalQuestions;
  final Duration duration;
  final Future<String?> saveFuture; // <-- Recibe la "tarea" de guardado

  const QuizResultsScreen({
    super.key,
    required this.level,
    required this.score,
    required this.totalQuestions,
    required this.duration,
    required this.saveFuture,
  });

  @override
  Widget build(BuildContext context) {
    final double percentage = totalQuestions > 0 ? (score / totalQuestions) * 100 : 0;
    final String timeString = "${duration.inMinutes.toString().padLeft(2, '0')}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}";
    final double scoreOutOfTen = totalQuestions > 0 ? (score / totalQuestions) * 10 : 0;

    String title;
    String subtitle;
    String imageUrl;
    // --- URLs DE IMÁGENES CORREGIDAS ---
    if (percentage >= 90) {
      title = "¡Resultado Excepcional!";
      subtitle = "Has dominado este nivel. ¡Sigue así!";
      imageUrl = "https://img.icons8.com/bubbles/256/trophy.png"; // URL Corregida
    } else if (percentage >= 60) {
      title = "¡Muy Bien Hecho!";
      subtitle = "Completaste el nivel con un buen resultado.";
      imageUrl = "https://img.icons8.com/bubbles/256/medal.png"; // URL Corregida
    } else {
      title = "¡Nivel Completado!";
      subtitle = "La práctica hace al maestro. ¡No te rindas!";
      imageUrl = "https://img.icons8.com/bubbles/256/star.png"; // URL Corregida
    }

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- INDICADOR DE ESTADO DE GUARDADO ---
              FutureBuilder<String?>(
                future: saveFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Row(mainAxisAlignment: MainAxisAlignment.center, children: [SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2)), SizedBox(width: 8), Text('Guardando...')]);
                  } else if (snapshot.hasError || snapshot.data != null) {
                    return const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.error, color: Colors.red), SizedBox(width: 8), Text('Error al guardar')]);
                  } else {
                    return const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.check_circle, color: Colors.green), SizedBox(width: 8), Text('Progreso Guardado')]);
                  }
                },
              ),
              const SizedBox(height: 20),
              Image.network(imageUrl, width: 150),
              const SizedBox(height: 20),
              Text(title, style: Theme.of(context).textTheme.headlineLarge, textAlign: TextAlign.center),
              Text(subtitle, style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ResultStat(label: 'Puntaje Obtenido', value: '${scoreOutOfTen.toStringAsFixed(1)} / 10'),
                  _ResultStat(label: 'Tiempo Tardado', value: timeString),
                  _ResultStat(label: 'Dificultad', value: level.difficulty),
                ],
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(MaterialPageRoute(
                        builder: (context) => StudentQuizScreen(level: level),
                      ));
                    },
                    child: const Text('Reintentar Nivel'),
                  ),
                  const SizedBox(width: 20),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Volver a Niveles'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ... (_ResultStat se mantiene igual)
class _ResultStat extends StatelessWidget {
  final String label;
  final String value;
  const _ResultStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}