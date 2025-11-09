    import 'package:flutter/material.dart';
    
    // Esta clase guardará las preferencias del usuario, como el tema.
    class SettingsData {
      final ThemeMode themeMode;
    
      SettingsData({
        this.themeMode = ThemeMode.system, // Por defecto, usará el tema del sistema.
      });
    }
    
