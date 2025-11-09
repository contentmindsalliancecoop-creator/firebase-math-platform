// lib/screens/auth/register_screen.dart
import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedRole = 'Estudiante';
  final _usernameController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _handleRegister() {
    if (_formKey.currentState!.validate()) {
      // TODO: Conectar con AuthService para registrar al usuario
      print('Rol: $_selectedRole');
      print('Username: ${_usernameController.text}');
      print('Full Name: ${_fullNameController.text}');
      print('Email: ${_emailController.text}');
      print('Password: [PROTEGIDO]');
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registro exitoso. Revisa tu correo para confirmar.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear una Cuenta'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppPaddings.large),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Selector de Rol
              DropdownButtonFormField<String>(
                value: _selectedRole,
                items: ['Estudiante', 'Profesor', 'Padre de Familia']
                    .map((label) => DropdownMenuItem(
                          value: label,
                          child: Text(label),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRole = value!;
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Soy un...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppPaddings.medium),
              
              // Campos de texto
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Nombre de Usuario', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Este campo es requerido' : null,
              ),
              const SizedBox(height: AppPaddings.medium),
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(labelText: 'Nombre Completo', border: OutlineInputBorder()),
                 validator: (value) => value!.isEmpty ? 'Este campo es requerido' : null,
              ),
              const SizedBox(height: AppPaddings.medium),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                 validator: (value) => value!.isEmpty || !value.contains('@') ? 'Ingresa un correo válido' : null,
              ),
              const SizedBox(height: AppPaddings.medium),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Contraseña', border: OutlineInputBorder()),
                 validator: (value) => value!.length < 6 ? 'La contraseña debe tener al menos 6 caracteres' : null,
              ),
              const SizedBox(height: AppPaddings.large),

              // Botón de registro
              ElevatedButton(
                onPressed: _handleRegister,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: AppPaddings.medium),
                   backgroundColor: AppColors.primary,
                   foregroundColor: Colors.white,
                ),
                child: const Text('Registrarse'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

