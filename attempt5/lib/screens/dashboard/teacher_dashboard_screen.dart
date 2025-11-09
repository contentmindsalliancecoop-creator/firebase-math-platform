import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../utils/constants.dart';
import '../auth/login_screen.dart';
import '../core/settings_screen.dart';
import '../../widgets/dashboard_card.dart';
import 'teacher/manage_classes_screen.dart';
import 'teacher/statistics_screen.dart';
import 'teacher/messages_inbox_screen.dart';


class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel del Profesor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Perfil',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => const SettingsScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Configuración',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => const SettingsScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () async {
              await authService.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppPaddings.large),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: AppPaddings.large,
          mainAxisSpacing: AppPaddings.large,
          children: [
            DashboardCard(
              icon: Icons.group_add_outlined,
              title: 'Gestionar Clases y Niveles',
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => const ManageClassesScreen()));
              },
            ),
            DashboardCard(
              icon: Icons.bar_chart_outlined,
              title: 'Estadísticas',
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => const StatisticsScreen()));
              },
            ),
            DashboardCard(
              icon: Icons.mail_outline,
              title: 'Buzón de Mensajes',
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => const MessagesInboxScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }
}

