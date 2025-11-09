import 'dart:async';
import 'package:flutter/material.dart';
import '../models/user_profile.dart'; // Para el Enum UserRole
import '../services/auth_service.dart';
import 'auth/login_screen.dart';

// Importamos todos los dashboards
import 'dashboard/student_dashboard_screen.dart';
import 'dashboard/teacher_dashboard_screen.dart';
import 'dashboard/parent_dashboard_screen.dart';
// import 'dashboard/admin_dashboard_screen.dart'; // Descomenta si tienes un dashboard de admin

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _redirect();
  }

  Future<void> _redirect() async {
    // Una pequeña espera para que la transición no sea tan abrupta
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    // 1. Verificamos si hay una sesión activa
    final user = _authService.currentUser;
    if (user == null) {
      // Si no hay sesión, vamos al Login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    } else {
      // 2. Si hay sesión, obtenemos el rol del usuario
      final role = await _authService.getUserRole();
      if (!mounted) return;

      // 3. Redirigimos al dashboard correspondiente
      Widget destination;
      switch (role) {
        case UserRole.teacher:
          destination = const TeacherDashboardScreen();
          break;
        case UserRole.parent:
          destination = const ParentDashboardScreen();
          break;
        // case UserRole.admin:
        //   destination = const AdminDashboard();
        //   break;
        case UserRole.student:
        default:
          destination = const StudentDashboardScreen();
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => destination),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('Iniciando plataforma...'),
          ],
        ),
      ),
    );
  }
}