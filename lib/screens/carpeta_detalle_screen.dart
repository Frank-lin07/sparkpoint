import 'package:flutter/material.dart';
import '../data/almacen.dart';
import '../models/moodboard.dart';
import '../theme/app_colors.dart';
import '../widgets/dialogos.dart';
import 'resultado_screen.dart';

class CarpetaDetalleScreen extends StatefulWidget {
  final Carpeta carpeta;

  const CarpetaDetalleScreen({super.key, required this.carpeta});

  @override
  State<CarpetaDetalleScreen> createState() => _CarpetaDetalleScreenState();
}

class _CarpetaDetalleScreenState extends State<CarpetaDetalleScreen> {
  void mensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> renombrar() async {
    final nuevo = await pedirTexto(
      context,
      titulo: 'Renombrar carpeta',
      inicial: widget.carpeta.nombre,
      hint: 'Nombre del proyecto',
    );
    if (nuevo == null || !mounted) return;

    if (nuevo.isEmpty) {
      mensaje('El nombre no puede estar vacío.');
      return;
    }
    final cambio = nuevo.toLowerCase() != widget.carpeta.nombre.toLowerCase();
    if (cambio && Almacen.existe(nuevo)) {
      mensaje('Ya existe una carpeta con ese nombre.');
      return;
    }

    setState(() => Almacen.renombrarCarpeta(widget.carpeta, nuevo));
  }

  Future<void> eliminarCarpeta() async {
    final n = widget.carpeta.moodboards.length;
    final ok = await confirmar(
      context,
      titulo: 'Eliminar carpeta',
      texto: n == 0
          ? '¿Eliminar la carpeta «${widget.carpeta.nombre}»?'
          : '¿Eliminar «${widget.carpeta.nombre}» y sus $n moodboards? No se puede deshacer.',
    );
    if (!ok || !mounted) return;

    Almacen.eliminarCarpeta(widget.carpeta);
    Navigator.pop(context);
  }

  Future<void> eliminarMoodboard(Moodboard m) async {
    final ok = await confirmar(
      context,
      titulo: 'Eliminar moodboard',
      texto: '¿Eliminar «${m.tema}»?',
    );
    if (!ok || !mounted) return;

    setState(() => Almacen.eliminarMoodboard(widget.carpeta, m));
  }

  void abrir(Moodboard m) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultadoScreen(moodboard: m, soloLectura: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final moods = widget.carpeta.moodboards;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.fondo,
        title: Text(widget.carpeta.nombre, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Renombrar',
            icon: const Icon(Icons.edit_outlined),
            onPressed: renombrar,
          ),
          IconButton(
            tooltip: 'Eliminar carpeta',
            icon: const Icon(Icons.delete_outline),
            onPressed: eliminarCarpeta,
          ),
        ],
      ),
      body: moods.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.folder_open,
                        size: 56, color: AppColors.textoSecundario),
                    const SizedBox(height: 12),
                    Text('Carpeta vacía',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      'Genera un moodboard y guárdalo aquí.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: moods.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final m = moods[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => abrir(m),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.superficie,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                m.tema,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Eliminar moodboard',
                              icon: const Icon(Icons.delete_outline,
                                  color: AppColors.textoSecundario),
                              onPressed: () => eliminarMoodboard(m),
                            ),
                          ],
                        ),
                        Text('Estilo ${m.estilo.nombre}',
                            style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (final c in m.paleta)
                              Expanded(
                                child: Container(
                                  height: 34,
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  decoration: BoxDecoration(
                                    color: c,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}