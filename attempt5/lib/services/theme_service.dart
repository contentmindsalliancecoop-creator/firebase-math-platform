import 'package:flutter/material.dart';

// 1. Usamos ChangeNotifier para que los widgets puedan "escuchar" los cambios de tema.
class ThemeService with ChangeNotifier {
  // 2. El estado inicial del tema será el del sistema.
  ThemeMode _themeMode = ThemeMode.system;

  // 3. Un "getter" para que el resto de la app pueda saber cuál es el tema actual.
  ThemeMode get themeMode => _themeMode;

  // 4. La función que cambiará el tema y notificará a los "oyentes".
  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return; // No hacemos nada si el tema ya es el mismo
    _themeMode = mode;
    notifyListeners(); // <-- ¡La magia sucede aquí! Avisa a la UI que debe redibujarse.
  }
}
