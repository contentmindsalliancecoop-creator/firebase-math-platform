import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/class_data.dart';

class ClassService {
  final _supabase = Supabase.instance.client;
// --- NUEVA FUNCIÓN (Lógica de attempt4) ---
  // Obtiene la lista de clases a las que pertenece el estudiante actual.
  Future<List<ClassInfo>> getMyClasses() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    try {
      final response = await _supabase
          .from('class_members')
          .select('classes(*, profiles!classes_teacher_id_fkey(full_name))')
          .eq('student_id', user.id);
      
      // Convertimos la lista de mapas en una lista de objetos ClassInfo
      return response.map((map) => ClassInfo.fromMap(map)).toList();
    } catch (e) {
      print('Error al obtener mis clases: $e');
      return [];
    }
  }

  // --- NUEVA FUNCIÓN (Lógica de attempt4) ---
  // Obtiene los niveles de una clase, incluyendo el progreso del estudiante, y los agrupa por tema.
  Future<Map<String, List<Level>>> getLevelsForClass(String classId) async {
    final userId = _supabase.auth.currentUser!.id;

    try {
      // 1. Obtenemos los niveles activos y su tema
      final levelsResponse = await _supabase
          .from('class_levels')
          .select('library_levels!inner(*, library_topics!inner(name))')
          .eq('class_id', classId)
          .eq('is_active', true);

      // 2. Obtenemos todo el progreso del estudiante
      final progressResponse = await _supabase
          .from('student_progress')
          .select('level_id, score')
          .eq('student_id', userId);

      // 3. Creamos un mapa para buscar fácilmente el puntaje de cada nivel
      final progressMap = {for (var item in progressResponse) item['level_id']: item['score']};

      // 4. Agrupamos los niveles por tema y añadimos el progreso
      final Map<String, List<Level>> groupedData = {};
      for (var row in levelsResponse) {
        final levelMap = row['library_levels'];
        levelMap['score'] = progressMap[levelMap['id']]; // Añadimos el puntaje

        final level = Level.fromMap(levelMap); // Creamos nuestro objeto Level
        final topicName = levelMap['library_topics']['name'] ?? 'Otros';
        
        if (!groupedData.containsKey(topicName)) {
          groupedData[topicName] = [];
        }
        groupedData[topicName]!.add(level);
      }
      return groupedData;
    } catch (e) {
      print('Error al obtener niveles y progreso: $e');
      return {};
    }
  }

  // --- FUNCIÓN PARA UNIRSE A UNA CLASE ---
  Future<String?> joinClassWithCode(String classCode) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      return 'No hay sesión de usuario activa.';
    }

    try {
      // 1. Buscamos la clase que corresponde a ese código.
      final classResponse = await _supabase
          .from('classes')
          .select('id')
          .eq('class_code', classCode)
          .single(); // Esperamos encontrar solo una.

      final classId = classResponse['id'];

      // 2. Insertamos al estudiante en la tabla 'class_members'.
      await _supabase.from('class_members').insert({
        'class_id': classId,
        'student_id': user.id,
      });

      return null; // Éxito
    } on PostgrestException catch (e) {
      // Manejamos errores comunes de la base de datos.
      if (e.code == 'PGRST116') { // Código de error para 'no rows returned'
        return 'El código de la clase no es válido.';
      }
      if (e.code == '23505') { // Código de error para 'unique constraint violation'
        return 'Ya eres miembro de esta clase.';
      }
      return 'Error al unirse a la clase. Inténtalo de nuevo.';
    } catch (e) {
      print('Error inesperado al unirse a clase: $e');
      return 'Ocurrió un error inesperado.';
    }
  }
}