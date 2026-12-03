import 'package:flutter/material.dart';
import '../data/almacen.dart';
import '../models/moodboard.dart';
import '../theme/app_colors.dart';
import '../widgets/dialogos.dart';
import 'carpeta_detalle_screen.dart';
import 'confirmacion_screen.dart';

class CarpetasScreen extends StatefulWidget {
  /// Si viene un moodboard, la pantalla funciona en modo "guardar".
  final Moodboard? porGuardar;

  const CarpetasScreen({super.key, this.porGuardar});

  @override
  State<CarpetasScreen> createState() => _CarpetasScreenState();
}

class _CarpetasScreenState extends State<CarpetasScreen> {
  Carpeta? elegida;
  String filtro = '';

  void mensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  /// Carpetas que coinciden con el filtro (nombre, tema o estilo).
  List<Carpeta> carpetasFiltradas() {
    final f = filtro.toLowerCase();
    final todas = Almacen.carpetas;
    if (f.isEmpty) return todas;

    return todas.where((c) {
      final porNombre = c.nombre.toLowerCase().contains(f);
      final porMoodboard = c.moodboards.any((m) =>
          m.tema.toLowerCase().contains(f) ||
          m.estilo.nombre.toLowerCase().contains(f));
      return porNombre || porMoodboard;
    }).toList();
  }

  Future<void> nuevaCarpeta() async {
    final nombre = await pedirTexto(
      context,
      titulo: 'Crear carpeta nueva',
      hint: 'Nombre del proyecto',
      accion: 'Crear',
    );
    if (nombre == null || !mounted) return;

    if (nombre.isEmpty) {
      mensaje('El nombre no puede estar vacío.');
      return;
    }
    if (Almacen.existe(nombre)) {
      mensaje('Ya existe una carpeta con ese nombre.');
      return;
    }

    setState(() {
      Almacen.crearCarpeta(nombre);
      elegida = Almacen.carpetas.last;
    });
  }

  Future<void> renombrar(Carpeta c) async {
    final nuevo = await pedirTexto(
      context,
      titulo: 'Renombrar carpeta',
      inicial: c.nombre,
      hint: 'Nombre del proyecto',
    );
    if (nuevo == null || !mounted) return;

    if (nuevo.isEmpty) {
      mensaje('El nombre no puede estar vacío.');
      return;
    }
    if (nuevo.toLowerCase() != c.nombre.toLowerCase() &&
        Almacen.existe(nuevo)) {
      mensaje('Ya existe una carpeta con ese nombre.');
      return;
    }

    setState(() => Almacen.renombrarCarpeta(c, nuevo));
  }

  Future<void> eliminar(Carpeta c) async {
    final ok = await confirmar(
      context,
      titulo: 'Eliminar carpeta',
      texto: '¿Eliminar «${c.nombre}» y todo su contenido?',
    );
    if (!ok || !mounted) return;

    setState(() {
      if (elegida == c) elegida = null;
      Almacen.eliminarCarpeta(c);
    });
  }

  Future<void> abrir(Carpeta c) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CarpetaDetalleScreen(carpeta: c)),
    );
    if (mounted) setState(() {});
  }

  void guardarAqui() {
    final destino = elegida;
    final m = widget.porGuardar;

    if (destino == null || m == null) {
      mensaje('Elige una carpeta primero.');
      return;
    }

    Almacen.guardar(m, destino);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ConfirmacionScreen.guardado(moodboard: m, carpeta: destino.nombre),
      ),
    );
  }

  Widget estadoVacio(String titulo, String texto) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.folder_open,
                size: 56, color: AppColors.textoSecundario),
            const SizedBox(height: 12),
            Text(titulo, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(texto,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final modoGuardar = widget.porGuardar != null;
    final visibles = carpetasFiltradas();

    return Scaffold(
      appBar: modoGuardar
          ? AppBar(
              backgroundColor: AppColors.fondo,
              title: const Text('Guardar en carpeta'),
            )
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(modoGuardar ? 'Elige un proyecto' : 'Mis carpetas',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              TextField(
                onChanged: (t) => setState(() => filtro = t.trim()),
                decoration: const InputDecoration(
                  hintText: 'Buscar proyecto, tema o estilo...',
                  prefixIcon:
                      Icon(Icons.search, color: AppColors.textoSecundario),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: nuevaCarpeta,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.superficie,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add, color: AppColors.amarillo),
                      SizedBox(width: 12),
                      Text('Crear carpeta nueva',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Almacen.carpetas.isEmpty
                    ? estadoVacio('Aún no tienes carpetas',
                        'Crea la primera para guardar tus moodboards.')
                    : visibles.isEmpty
                        ? estadoVacio('Sin resultados',
                            'No se encontraron proyectos.')
                        : ListView.separated(
                            itemCount: visibles.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final c = visibles[i];
                              final activa = c == elegida;
                              final n = c.moodboards.length;

                              return InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => modoGuardar
                                    ? setState(() => elegida = c)
                                    : abrir(c),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.superficie,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: activa
                                          ? AppColors.amarillo
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.folder,
                                          color: activa
                                              ? AppColors.amarillo
                                              : AppColors.textoSecundario),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(c.nombre,
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelLarge),
                                            Text(
                                                '$n ${n == 1 ? 'moodboard' : 'moodboards'}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium),
                                          ],
                                        ),
                                      ),
                                      if (modoGuardar && activa)
                                        const Icon(Icons.check_circle,
                                            color: AppColors.amarillo)
                                      else if (!modoGuardar)
                                        PopupMenuButton<String>(
                                          color: AppColors.superficie,
                                          onSelected: (v) {
                                            if (v == 'renombrar') renombrar(c);
                                            if (v == 'eliminar') eliminar(c);
                                          },
                                          itemBuilder: (_) => const [
                                            PopupMenuItem(
                                                value: 'renombrar',
                                                child: Text('Renombrar')),
                                            PopupMenuItem(
                                                value: 'eliminar',
                                                child: Text('Eliminar')),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
              if (modoGuardar) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: AppColors.degradado,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: guardarAqui,
                    child: const Text('Guardar aquí',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, color: Colors.black)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}