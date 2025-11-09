// lib/services/profile_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';

class ProfileService {
  final _supabase = Supabase.instance.client;

  // --- FUNCIÓN PARA OBTENER EL PERFIL DEL USUARIO ACTUAL ---
  Future<UserProfile?> getProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      // Si no hay usuario logueado, no podemos buscar un perfil.
      return null;
    }

    try {
      // Hacemos una consulta a la tabla 'profiles'
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id) // Donde el 'id' coincida con el del usuario logueado
          .single(); // Esperamos un único resultado

      // Usamos nuestro factory constructor para convertir el mapa en un objeto UserProfile
      return UserProfile.fromMap(response);

    } catch (e) {
      print('Error al obtener el perfil: $e');
      return null;
    }
  }
// --- NUEVA FUNCIÓN ---
  // Actualiza el perfil del usuario en la base de datos.
  Future<String?> updateProfile({
    required String username,
    required String fullName,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      return 'No hay sesión de usuario activa.';
    }

    try {
      await _supabase.from('profiles').update({
        'username': username,
        'full_name': fullName,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', user.id); // Asegura que solo actualizamos el registro del usuario actual.

      return null; // Retorna null si la actualización fue exitosa.
    } catch (e) {
      print('Error al actualizar el perfil: $e');
      return 'Ocurrió un error al guardar los cambios.';
    }
  }
}