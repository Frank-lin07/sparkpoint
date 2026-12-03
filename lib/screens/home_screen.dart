import 'package:flutter/material.dart';
import '../data/almacen.dart';
import '../theme/app_colors.dart';
import '../widgets/logo_spark.dart';
import 'carpeta_detalle_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback alCrear;
  final VoidCallback alVerCarpetas;

  const HomeScreen({
    super.key,
    required this.alCrear,
    required this.alVerCarpetas,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Widget tarjetaCarpeta(Carpeta c) {
    // El degradado sale de la paleta del último moodboard guardado.
    final colores = c.moodboards.length >= 2
        ? [c.moodboards.last.paleta[0], c.moodboards.last.paleta[1]]
        : [AppColors.amarillo, AppColors.naranja];
    final n = c.moodboards.length;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CarpetaDetalleScreen(carpeta: c)),
        );
        if (mounted) setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.superficie,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colores),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 10),
            Text(c.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            Text('$n ${n == 1 ? 'moodboard' : 'moodboards'}',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recientes = Almacen.carpetas.reversed.take(4).toList();
    final nombre = Almacen.usuarioActual?.nombre ?? 'diseñador';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const LogoSpark(tamano: 28),
                const SizedBox(width: 8),
                Text('Spark Point',
                    style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 24),
            Text('¡Hola, $nombre!',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text('¿Qué idea vamos a encender hoy?',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.superficie,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nuevo moodboard',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Elige un tema y un estilo y obtén una base visual.',
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 16),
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
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: widget.alCrear,
                      child: const Text('Comenzar',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.black)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tus proyectos',
                    style: Theme.of(context).textTheme.titleLarge),
                if (Almacen.carpetas.length > 4)
                  TextButton(
                    onPressed: widget.alVerCarpetas,
                    child: const Text('Ver todos'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (recientes.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.superficie,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.folder_open,
                        size: 44, color: AppColors.textoSecundario),
                    const SizedBox(height: 10),
                    Text('Aún no tienes proyectos',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 4),
                    Text('Crea tu primer moodboard y guárdalo en una carpeta.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recientes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 160,
                ),
                itemBuilder: (_, i) => tarjetaCarpeta(recientes[i]),
              ),
          ],
        ),
      ),
    );
  }
}