import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../models/moodboard.dart';
import '../theme/app_colors.dart';

/// Hoja inferior para compartir un moodboard.
void mostrarCompartir(BuildContext contexto, Moodboard moodboard) {
  final mensajes = ScaffoldMessenger.of(contexto);

  showModalBottomSheet(
    context: contexto,
    backgroundColor: AppColors.superficie,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (hoja) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Compartir moodboard',
                style: Theme.of(contexto).textTheme.titleLarge),
            const SizedBox(height: 8),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.fondo,
                child: Icon(Icons.share, color: AppColors.amarillo),
              ),
              title: const Text('Compartir'),
              subtitle: const Text('WhatsApp, correo, redes y más'),
              onTap: () async {
                Navigator.pop(hoja);
                await SharePlus.instance.share(
                  ShareParams(
                    text: moodboard.resumenTexto(),
                    subject: 'Moodboard ${moodboard.tema}',
                  ),
                );
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.fondo,
                child: Icon(Icons.copy, color: AppColors.amarillo),
              ),
              title: const Text('Copiar texto'),
              onTap: () async {
                Navigator.pop(hoja);
                await Clipboard.setData(
                    ClipboardData(text: moodboard.resumenTexto()));
                mensajes.showSnackBar(
                  const SnackBar(content: Text('Copiado al portapapeles.')),
                );
              },
            ),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(hoja),
                child: const Text('Cancelar'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}