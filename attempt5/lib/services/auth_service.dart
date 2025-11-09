import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';

class AuthService {
  final _supabase = Supabase.instance.client;

  /// Propiedad para obtener el usuario actual de Supabase.
  User? get currentUser => _supabase.auth.currentUser;

  /// Registra un nuevo usuario y crea su perfil manualmente.
  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String username,
    required UserRole role,
  }) async {
    try {
      // --- PASO 1: Registrar al usuario en el sistema de autenticación ---
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      // Verificamos que el usuario se haya creado correctamente
      if (authResponse.user == null) {
        return 'No se pudo crear el usuario. Inténtalo de nuevo.';
      }
      
      // --- PASO 2: Insertar el perfil manualmente en la tabla 'profiles' ---
      await _supabase.from('profiles').insert({
        'id': authResponse.user!.id,
        'full_name': fullName,
        'username': username,
        'role': role.name, // .name convierte el enum (UserRole.student) a "student"
      });

      return null; // Si ambos pasos son exitosos, retornamos null (sin error)

    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      // Captura cualquier otro error, como un problema al insertar en 'profiles'
      print('Error en signUp: $e');
      return 'Ocurrió un error al crear tu perfil.';
    }
  }

  /// Inicia sesión con email y contraseña.
  Future<String?> signInWithEmail({required String email, required String password}) async {
    try {
      await _supabase.auth.signInWithPassword(email: email, password: password);
      return null;
    } on AuthException catch (e) {
      return e.message;
    }
  }

  /// Cierra la sesión del usuario actual.
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
  
  /// Obtiene el rol del usuario actual desde la tabla 'profiles'.
  Future<UserRole> getUserRole() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return UserRole.student;
    
    try {
      final response = await _supabase
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .single();

      final roleString = response['role'];
      switch (roleString) {
        case 'teacher': return UserRole.teacher;
        case 'parent': return UserRole.parent;
        case 'admin': return UserRole.admin;
        default: return UserRole.student;
      }
    } catch (e) {
      print('Error obteniendo el rol del usuario: $e');
      return UserRole.student;
    }
  }

  /// Actualiza la contraseña del usuario.
  Future<String?> updatePassword(String newPassword) async {
    try {
      await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return null; // Éxito
    } on AuthException catch (e) {
      return e.message; // Devuelve el mensaje de error
    }
  }
}