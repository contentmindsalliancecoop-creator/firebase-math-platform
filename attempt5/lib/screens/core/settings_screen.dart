import 'package:flutter/material.dart';
import '../../main.dart';
import '../../models/user_profile.dart';
import '../../services/class_service.dart'; // <-- 1. Importamos el nuevo servicio
import '../../services/profile_service.dart';
import '../../utils/constants.dart';
import 'update_password_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Perfil y Configuración'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.person), text: 'Editar Perfil'),
              Tab(icon: Icon(Icons.settings), text: 'Ajustes'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ProfileEditor(),
            AppSettings(),
          ],
        ),
      ),
    );
  }
}

// ... (El widget AppSettings se mantiene igual)
class AppSettings extends StatelessWidget {
  const AppSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(8.0),
      children: [
        ListTile(
          leading: const Icon(Icons.password_rounded),
          title: const Text('Cambiar contraseña'),
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => const UpdatePasswordScreen(),
            ));
          },
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tema de la aplicación', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('Sistema'), icon: Icon(Icons.brightness_auto)),
                  ButtonSegment(value: ThemeMode.light, label: Text('Claro'), icon: Icon(Icons.wb_sunny)),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Oscuro'), icon: Icon(Icons.nightlight_round)),
                ],
                selected: {themeService.themeMode},
                onSelectionChanged: (newSelection) {
                  themeService.setThemeMode(newSelection.first);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ... (El widget ProfileEditor se mantiene igual)
class ProfileEditor extends StatefulWidget {
  const ProfileEditor({super.key});

  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor> {
  final _profileService = ProfileService();
  late Future<UserProfile?> _userProfileFuture;

  @override
  void initState() {
    super.initState();
    _userProfileFuture = _profileService.getProfile();
  }

  void _reloadProfile() {
    setState(() {
      _userProfileFuture = _profileService.getProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile?>(
      future: _userProfileFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(child: Text('No se pudo cargar el perfil.'));
        }
        final userProfile = snapshot.data!;
        return EditProfileForm(
          userProfile: userProfile,
          onProfileUpdated: _reloadProfile,
        );
      },
    );
  }
}


// --- FORMULARIO DE EDICIÓN (CON LÓGICA CONDICIONAL Y FUNCIONAL) ---
class EditProfileForm extends StatefulWidget {
  final UserProfile userProfile;
  final VoidCallback onProfileUpdated;

  const EditProfileForm({
    super.key, 
    required this.userProfile,
    required this.onProfileUpdated,
  });

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _profileService = ProfileService();
  final _classService = ClassService(); // <-- 2. Instancia del nuevo servicio
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _usernameController.text = widget.userProfile.username ?? '';
    _fullNameController.text = widget.userProfile.fullName ?? '';
  }
  
  // ... (La función _handleUpdateProfile se mantiene igual)
  Future<void> _handleUpdateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    final error = await _profileService.updateProfile(
      username: _usernameController.text.trim(),
      fullName: _fullNameController.text.trim(),
    );

    if (mounted) {
      if (error == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil actualizado con éxito'), backgroundColor: Colors.green),
        );
        widget.onProfileUpdated();
      } else {
         ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  // --- 3. NUEVA FUNCIÓN PARA UNIRSE A CLASE ---
  Future<void> _joinNewClass() async {
    final codeController = TextEditingController();
    
    // Mostramos un diálogo para que el estudiante ingrese el código.
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unirse a una Nueva Clase'),
        content: TextField(
          controller: codeController,
          decoration: const InputDecoration(hintText: 'Ingresa el código de la clase'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (codeController.text.isNotEmpty) {
                Navigator.of(context).pop(codeController.text);
              }
            },
            child: const Text('Unirse'),
          ),
        ],
      ),
    );

    // Si el usuario ingresó un código y presionó "Unirse"...
    if (result != null && result.isNotEmpty) {
      final error = await _classService.joinClassWithCode(result.trim());

      if (mounted) {
        if (error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('¡Te has unido a la clase con éxito!'), backgroundColor: Colors.green),
          );
          // TODO: Opcionalmente, podrías recargar la lista de clases aquí.
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppPaddings.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ... (Los TextFormFields para email, username y full name se mantienen igual)
            TextFormField(
              initialValue: widget.userProfile.id,
              decoration: const InputDecoration(labelText: 'Email (no editable)', border: OutlineInputBorder()),
              enabled: false,
            ),
            const SizedBox(height: AppPaddings.medium),
            TextFormField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Nombre de usuario', border: OutlineInputBorder()),
              validator: (value) => value == null || value.isEmpty ? 'Este campo es obligatorio' : null,
            ),
            const SizedBox(height: AppPaddings.medium),
            TextFormField(
              controller: _fullNameController,
              decoration: const InputDecoration(labelText: 'Nombre Completo', border: OutlineInputBorder()),
              validator: (value) => value == null || value.isEmpty ? 'Este campo es obligatorio' : null,
            ),
            const SizedBox(height: AppPaddings.large),
            ElevatedButton(
              onPressed: _isLoading ? null : _handleUpdateProfile,
              child: Text(_isLoading ? 'Guardando...' : 'Actualizar Perfil'),
            ),
            const Divider(height: 40),

            // --- 4. LÓGICA CONDICIONAL ---
            // El botón solo se construye si el rol del usuario es 'student'.
            if (widget.userProfile.role == UserRole.student)
              OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Unirse a una Nueva Clase'),
                onPressed: _joinNewClass,
              ),
          ],
        ),
      ),
    );
  }
}