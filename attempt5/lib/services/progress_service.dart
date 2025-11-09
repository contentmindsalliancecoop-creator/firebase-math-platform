import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProgressService {
  final _supabase = Supabase.instance.client;

  Future<String?> saveQuizResult({
    required String levelId,
    required int score,
    required int totalQuestions,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return 'No hay sesión de usuario.';

    // --- LA CORRECCIÓN DEFINITIVA ESTÁ AQUÍ ---
    // 1. Calculamos la puntuación sobre 10
    final double scoreOutOfTen = totalQuestions > 0 ? (score / totalQuestions) * 10 : 0.0;
    
    // 2. Redondeamos a UN decimal, igual que en el código JS funcional.
    final double finalScore = double.parse(scoreOutOfTen.toStringAsFixed(1));
    // ---------------------------------------------
    
    final isCompleted = finalScore >= 5.0;

    try {
      final oldProgress = await _supabase
          .from('student_progress')
          .select('id, score, completed_at, attempt_number')
          .match({'student_id': user.id, 'level_id': levelId})
          .maybeSingle();

      if (oldProgress != null) {
        // --- LÓGICA DE ACTUALIZACIÓN ---
        final previousScore = (oldProgress['score'] ?? 0.0).toDouble();
        final scoreToSave = max(previousScore, finalScore); // Guardamos la más alta

        final newAttemptNumber = (oldProgress['attempt_number'] ?? 0) + 1;

        await _supabase.from('student_progress').update({
          'score': scoreToSave,
          'completed_at': (isCompleted || oldProgress['completed_at'] != null) ? DateTime.now().toIso8601String() : null,
          'attempt_number': newAttemptNumber,
          'attempted_at': DateTime.now().toIso8601String(),
        }).eq('id', oldProgress['id']);
        
      } else {
        // --- LÓGICA DE INSERCIÓN ---
        await _supabase.from('student_progress').insert({
          'student_id': user.id,
          'level_id': levelId,
          'score': finalScore,
          'completed_at': isCompleted ? DateTime.now().toIso8601String() : null,
          'attempt_number': 1,
          'attempted_at': DateTime.now().toIso8601String(),
        });
      }
      return null;
    } catch (e) {
      print('Error al guardar progreso: $e');
      return 'No se pudo guardar tu progreso.';
    }
  }

  Future<String?> restartLevel(String levelId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return 'No hay sesión de usuario.';
    try {
      await _supabase
          .from('student_progress')
          .delete()
          .match({'student_id': user.id, 'level_id': levelId});
      return null;
    } catch (e) {
      print('Error al reiniciar nivel: $e');
      return 'No se pudo reiniciar el nivel.';
    }
  }
}