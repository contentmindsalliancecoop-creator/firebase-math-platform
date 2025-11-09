import 'package:flutter/material.dart';

class MessagesInboxScreen extends StatelessWidget {
  const MessagesInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buzón de Mensajes'),
      ),
      body: const Center(
        child: Text('Contenido para el buzón de mensajes del profesor'),
      ),
    );
  }
}
