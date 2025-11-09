import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/splash_screen.dart';
import 'services/theme_service.dart';
final ThemeService themeService = ThemeService();
Future<void> main() async {
  // 1. Asegura que los bindings de Flutter estén inicializados.
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inicializa Supabase con tu URL y clave anónima.
  await Supabase.initialize(
    url: 'https://qiopngykkrpndatbywcm.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFpb3BuZ3lra3JwbmRhdGJ5d2NtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTk3Nzg2MjgsImV4cCI6MjA3NTM1NDYyOH0.oN-LPkECH4V_9y20F4zPvlRlMVOAe0_pb5QQqLyf1zA',
  );
  
  // 3. Ejecuta la aplicación principal.
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 3. Usamos AnimatedBuilder para que escuche los cambios en themeService
    return AnimatedBuilder(
      animation: themeService,
      builder: (context, child) {
        return MaterialApp(
          title: 'Plataforma Educativa',
          debugShowCheckedModeBanner: false,
          
          // 4. El themeMode ahora viene directamente del servicio.
          themeMode: themeService.themeMode, 
          theme: ThemeData.light(useMaterial3: true).copyWith(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          ),
          darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark),
          ),
          
          home: const SplashScreen(),
        );
      },
    );
  }
}