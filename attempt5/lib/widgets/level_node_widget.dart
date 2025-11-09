import 'package:flutter/material.dart';
import '../models/class_data.dart';

enum LevelNodeStatus { locked, unlocked, completed }

class LevelNodeWidget extends StatelessWidget {
  final Level level;
  final LevelNodeStatus status;
  final VoidCallback onTap;

  const LevelNodeWidget({
    super.key,
    required this.level,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color iconColor;
    Color textColor;
    IconData centerIcon;

    // Colores que se adaptan al tema actual de la app
    final theme = Theme.of(context);

    switch (status) {
      case LevelNodeStatus.completed:
        backgroundColor = Colors.green.shade400;
        iconColor = theme.colorScheme.onPrimary;
        textColor = theme.textTheme.bodyLarge!.color!;
        centerIcon = Icons.check_rounded;
        break;
      case LevelNodeStatus.unlocked:
        backgroundColor = theme.colorScheme.primary;
        iconColor = theme.colorScheme.onPrimary;
        textColor = theme.textTheme.bodyLarge!.color!;
        centerIcon = Icons.play_arrow_rounded;
        break;
      case LevelNodeStatus.locked:
        backgroundColor = theme.disabledColor.withOpacity(0.2);
        iconColor = theme.disabledColor;
        textColor = theme.disabledColor;
        centerIcon = Icons.lock_rounded;
        break;
    }

    return GestureDetector(
      onTap: status != LevelNodeStatus.locked ? onTap : null,
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: backgroundColor,
              border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5), width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Icon(centerIcon, color: iconColor, size: 40),
          ),
          const SizedBox(height: 8),
          Text(
            level.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}