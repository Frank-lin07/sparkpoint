import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LegalScreen extends StatelessWidget {
  final String titulo;
  final List<List<String>> secciones;

  const LegalScreen({super.key, required this.titulo, required this.secciones});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.fondo, title: Text(titulo)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final s in secciones) ...[
            Text(s[0], style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(s[1], style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}