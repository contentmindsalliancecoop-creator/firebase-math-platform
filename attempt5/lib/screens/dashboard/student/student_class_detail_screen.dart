import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../../../models/class_data.dart';
import '../../../services/class_service.dart';
import '../../../services/progress_service.dart';
import '../../../widgets/level_node_widget.dart';
import 'student_quiz_screen.dart';

class StudentClassDetailScreen extends StatefulWidget {
  final ClassInfo classInfo;
  const StudentClassDetailScreen({super.key, required this.classInfo});

  @override
  State<StudentClassDetailScreen> createState() => _StudentClassDetailScreenState();
}

class _StudentClassDetailScreenState extends State<StudentClassDetailScreen> {
  final ClassService _classService = ClassService();
  late Future<Map<String, List<Level>>> _contentFuture;

  @override
  void initState() {
    super.initState();
    _contentFuture = _classService.getLevelsForClass(widget.classInfo.id);
  }

  void _refreshContent() {
    setState(() {
      _contentFuture = _classService.getLevelsForClass(widget.classInfo.id);
    });
  }

  Future<void> _onLevelTapped(Level level) async {
    if (level.isCompleted) {
      await _showLevelStatusDialog(level);
    } else {
      await _startQuiz(level);
    }
    _refreshContent();
  }

  Future<void> _startQuiz(Level level) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => StudentQuizScreen(level: level),
    ));
  }

  Future<void> _showLevelStatusDialog(Level level) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(level.title),
        content: Text('Ya completaste este nivel.\nPuntuación más alta: ${level.score}'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cerrar')),
          ElevatedButton(onPressed: () async {
            await ProgressService().restartLevel(level.id);
            if(context.mounted) {
              Navigator.of(context).pop();
              await _startQuiz(level);
            }
          }, child: const Text('Reiniciar')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.classInfo.name)),
      body: FutureBuilder<Map<String, List<Level>>>(
        future: _contentFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final groupedData = snapshot.data ?? {};
          if (groupedData.isEmpty) {
            return const Center(child: Text('No hay contenido en esta clase.'));
          }

          final allLevels = groupedData.values.expand((levels) => levels).toList();
          int firstUnlockedIndex = allLevels.indexWhere((level) => !level.isCompleted);
          if (firstUnlockedIndex == -1) {
            firstUnlockedIndex = allLevels.length;
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            itemCount: allLevels.length,
            itemBuilder: (context, index) {
              final level = allLevels[index];
              LevelNodeStatus status;
              if (level.isCompleted) {
                status = LevelNodeStatus.completed;
              } else if (index == firstUnlockedIndex) {
                status = LevelNodeStatus.unlocked;
              } else {
                status = LevelNodeStatus.locked;
              }

              final bool isLeftAligned = index % 4 == 0 || index % 4 == 3;
              final bool isLastItem = index == allLevels.length - 1;

              return SizedBox(
                height: 180, // Altura fija para cada "segmento" del camino
                child: Stack(
                  children: [
                    // --- DIBUJO DE LA LÍNEA DE CONEXIÓN ---
                    if (!isLastItem)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: PathPainter(
                            isLeft: isLeftAligned,
                            isNextLeft: (index + 1) % 4 == 0 || (index + 1) % 4 == 3,
                            color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                          ),
                        ),
                      ),
                    // --- NODO DEL NIVEL ---
                    Align(
                      alignment: isLeftAligned ? Alignment.centerLeft : Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 50.0),
                        child: LevelNodeWidget(
                          level: level,
                          status: status,
                          onTap: () => _onLevelTapped(level),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// --- WIDGET PARA DIBUJAR LAS LÍNEAS CURVAS ---
class PathPainter extends CustomPainter {
  final bool isLeft;
  final bool isNextLeft;
  final Color color;

  PathPainter({required this.isLeft, required this.isNextLeft, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final double startX = isLeft ? 90 : size.width - 90;
    final double startY = size.height * 0.4;
    
    path.moveTo(startX, startY);

    if (isLeft == isNextLeft) {
      // Dibuja una línea vertical si la alineación no cambia
      path.lineTo(startX, size.height);
    } else {
      // Dibuja una curva en 'S' para conectar al otro lado
      final double endX = isNextLeft ? 90 : size.width - 90;
      path.cubicTo(
        startX, size.height * 0.8, // Punto de control 1 (hacia abajo)
        endX, size.height,         // Punto de control 2 (hacia el otro lado)
        endX, size.height + 40,    // Punto final (un poco más abajo en la siguiente celda)
      );
    }
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}