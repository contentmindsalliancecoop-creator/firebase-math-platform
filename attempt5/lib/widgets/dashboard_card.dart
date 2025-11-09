import 'package:flutter/material.dart';
import '../utils/constants.dart'; // Asegúrate de que este archivo exista y tenga los colores y paddings

class DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? textColor;

  const DashboardCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.backgroundColor,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    // Usamos Theme.of(context) para obtener los colores del tema actual
    final cardBgColor = backgroundColor ?? Theme.of(context).cardColor; // Usar cardColor del tema
    final cardIconColor = iconColor ?? Theme.of(context).colorScheme.primary; // Usar color primario del tema
    final cardTextColor = textColor ?? Theme.of(context).textTheme.bodyLarge?.color; // Usar color de texto del tema

    return Card(
      color: cardBgColor,
      elevation: 4, // Una sombra sutil para darle profundidad
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppPaddings.medium), // Bordes redondeados
      ),
      child: InkWell( // Para que toda la tarjeta sea clickable y tenga efecto visual al presionar
        borderRadius: BorderRadius.circular(AppPaddings.medium),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppPaddings.large),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48, // Icono grande
                color: cardIconColor,
              ),
              const SizedBox(height: AppPaddings.medium),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: cardTextColor,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
