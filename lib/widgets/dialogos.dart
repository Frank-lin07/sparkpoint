import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'package:flutter/services.dart';

Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String texto,
  String accion = 'Eliminar',
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.superficie,
      title: Text(titulo),
      content: Text(texto),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(accion, style: const TextStyle(color: Colors.redAccent)),
        ),
      ],
    ),
  );
  return r ?? false;
}

Future<String?> pedirTexto(
  BuildContext context, {
  required String titulo,
  String inicial = '',
  String hint = '',
  String accion = 'Guardar',
}) {
  final ctrl = TextEditingController(text: inicial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.superficie,
      title: Text(titulo),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        decoration: InputDecoration(hintText: hint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
          child: Text(accion),
        ),
      ],
    ),
  );
}

/// Muestra el código de recuperación una sola vez, con botón de copiar.
Future<void> mostrarCodigo(BuildContext context, String codigo) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.superficie,
      title: const Text('Tu código de recuperación'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
              'Guárdalo en un lugar seguro. Lo necesitarás si olvidas tu contraseña.'),
          const SizedBox(height: 16),
          SelectableText(
            codigo,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              color: AppColors.amarillo,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Clipboard.setData(ClipboardData(text: codigo)),
          child: const Text('Copiar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Ya lo guardé'),
        ),
      ],
    ),
  );
}