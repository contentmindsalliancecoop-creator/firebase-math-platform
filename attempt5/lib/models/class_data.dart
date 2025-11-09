// Este archivo contendrá todos los modelos relacionados con las clases y niveles.

// Modelo para una Clase
class ClassInfo {
  final String id;
  final String name;
  final String teacherName;

  ClassInfo({required this.id, required this.name, required this.teacherName});

  factory ClassInfo.fromMap(Map<String, dynamic> map) {
  // El mapa de Supabase viene anidado, así que primero accedemos a los datos de la clase.
  final classData = map['classes']; 
  
  return ClassInfo(
    // Toma el 'id' (que es un número) y lo convierte a String.
    // Esta fue la corrección que hicimos para evitar el error.
    id: (classData['id'] ?? '').toString(), 
    
    // Toma el 'class_name' (que ya es texto).
    name: classData['class_name'] ?? 'Sin nombre', 
    
    // Toma el 'full_name' del profesor desde la relación anidada.
    teacherName: classData['profiles']?['full_name'] ?? 'Profesor no asignado', 
  );
}
}

// Modelo para un Nivel de aprendizaje
class Level {
  final String id;
  final String title;
  final String difficulty;
  final Map<String, dynamic> content; // El JSON de las preguntas
  final int? score; // El puntaje del estudiante (puede ser nulo)

  Level({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.content,
    this.score,
  });
  
  bool get isCompleted => score != null; // Un nivel está completo si tiene puntaje

  factory Level.fromMap(Map<String, dynamic> map) {
    return Level(
      id: (map['id'] ?? '').toString(),
      title: map['title'] ?? 'Nivel sin título',
      difficulty: map['difficulty'] ?? 'Normal',
      content: map['content'] ?? {},
      score: map['score'], // El puntaje se añade por separado
    );
  }
}