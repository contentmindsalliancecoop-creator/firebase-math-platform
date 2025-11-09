import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/class_service.dart'; // <-- Importamos ClassService
import '../../models/class_data.dart';    // <-- Importamos nuestros modelos
import '../auth/login_screen.dart';
import '../core/settings_screen.dart';
import 'student/student_class_detail_screen.dart'; // <-- Pantalla de detalle que crearemos

class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  final ClassService _classService = ClassService();
  late Future<List<ClassInfo>> _myClassesFuture;

  @override
  void initState() {
    super.initState();
    _myClassesFuture = _classService.getMyClasses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Clases'),
        actions: [
          IconButton(icon: const Icon(Icons.person_outline), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const SettingsScreen()))),
          IconButton(icon: const Icon(Icons.logout), onPressed: () async {
            await AuthService().signOut();
            if(context.mounted) Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
          }),
        ],
      ),
      body: FutureBuilder<List<ClassInfo>>(
        future: _myClassesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final myClasses = snapshot.data!;
          if (myClasses.isEmpty) {
            return const Center(child: Text('Aún no te has unido a ninguna clase.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: myClasses.length,
            itemBuilder: (context, index) {
              final classInfo = myClasses[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16.0),
                child: ListTile(
                  leading: const Icon(Icons.school_outlined, size: 40),
                  title: Text(classInfo.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Profesor: ${classInfo.teacherName}'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => StudentClassDetailScreen(classInfo: classInfo),
                    ));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}