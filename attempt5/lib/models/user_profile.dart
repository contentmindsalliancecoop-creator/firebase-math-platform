// lib/models/user_profile.dart
import 'package:flutter/foundation.dart';

// Definimos un Enum para los roles para evitar errores de tipeo.
enum UserRole { student, teacher, parent, admin }

class UserProfile {
  final String id;
  final String? username;
  final String? fullName;
  final UserRole role; // <-- Usamos el Enum para el rol
  final bool isActive;
  final DateTime? updatedAt;

  UserProfile({
    required this.id,
    this.username,
    this.fullName,
    required this.role,
    this.isActive = true, // Valor por defecto
    this.updatedAt,
  });

  // Un método 'copyWith' es muy útil para actualizar objetos inmutables.
  UserProfile copyWith({
    String? id,
    String? username,
    String? fullName,
    UserRole? role,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Un "factory constructor" para crear un UserProfile desde el JSON que nos da Supabase.
  factory UserProfile.fromMap(Map<String, dynamic> map) {
    // Convertimos el texto del rol de la DB a nuestro Enum
    UserRole role;
    switch (map['role']) {
      case 'teacher':
        role = UserRole.teacher;
        break;
      case 'parent':
        role = UserRole.parent;
        break;
      case 'admin':
        role = UserRole.admin;
        break;
      default:
        role = UserRole.student;
    }
    
    return UserProfile(
      id: map['id'] ?? '',
      username: map['username'],
      fullName: map['full_name'],
      role: role,
      isActive: map['is_active'] ?? true,
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
    );
  }
}

