import 'package:flutter/material.dart';
import '../data/almacen.dart';
import '../theme/app_colors.dart';
import '../widgets/dialogos.dart';
import 'login_screen.dart';
import 'package:share_plus/share_plus.dart';
import '../data/textos_legales.dart';
import 'legal_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  Usuario get usuario => Almacen.usuarioActual!;

  void mensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  void irALogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (ruta) => false,
    );
  }

  Future<void> cerrarSesion() async {
    final ok = await confirmar(
      context,
      titulo: 'Cerrar sesión',
      texto: '¿Quieres salir de tu cuenta?',
      accion: 'Salir',
    );
    if (!ok || !mounted) return;

    Almacen.cerrarSesion();
    irALogin();
  }

  Future<void> editarCorreo() async {
    final nuevo = await pedirTexto(
      context,
      titulo: 'Cambiar correo',
      inicial: usuario.correo,
      hint: 'tucorreo@ejemplo.com',
    );
    if (nuevo == null || !mounted) return;

    final valido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(nuevo);
    if (!valido) {
      mensaje('Escribe un correo válido.');
      return;
    }
    if (Almacen.correoEnUso(nuevo)) {
      mensaje('Ese correo ya está registrado.');
      return;
    }

    setState(() => Almacen.cambiarCorreo(nuevo));
    mensaje('Correo actualizado.');
  }

  Future<void> cambiarClave() async {
    final actualCtrl = TextEditingController();
    final nuevaCtrl = TextEditingController();
    final repetirCtrl = TextEditingController();
    String? error;

    final guardado = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogo) => AlertDialog(
          backgroundColor: AppColors.superficie,
          title: const Text('Cambiar contraseña'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: actualCtrl,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'Contraseña actual'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nuevaCtrl,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'Contraseña nueva'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: repetirCtrl,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'Repite la nueva'),
              ),
              if (error != null) ...[
                const SizedBox(height: 10),
                Text(error!, style: const TextStyle(color: Colors.redAccent)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                if (!usuario.claveCorrecta(actualCtrl.text)) {
                  setDialogo(() => error = 'La contraseña actual no es correcta.');
                } else if (nuevaCtrl.text.length < 6) {
                  setDialogo(() => error = 'La nueva debe tener mínimo 6 caracteres.');
                } else if (nuevaCtrl.text != repetirCtrl.text) {
                  setDialogo(() => error = 'Las contraseñas nuevas no coinciden.');
                } else {
                  Navigator.pop(ctx, true);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    final nueva = nuevaCtrl.text;
    actualCtrl.dispose();
    nuevaCtrl.dispose();
    repetirCtrl.dispose();

    if (guardado == true) {
      Almacen.cambiarClave(nueva);
      if (mounted) mensaje('Contraseña actualizada.');
    }
  }

    Future<void> generarCodigo() async {
    final ok = await confirmar(
      context,
      titulo: 'Código de recuperación',
      texto: 'Se generará un código nuevo y el anterior dejará de servir.',
      accion: 'Generar',
    );
    if (!ok || !mounted) return;

    final codigo = usuario.asignarCodigo();
    Almacen.guardarCambios();
    await mostrarCodigo(context, codigo);
  }

    void abrirLegal(String titulo, List<List<String>> secciones) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LegalScreen(titulo: titulo, secciones: secciones),
      ),
    );
  }

  Future<void> compartirApp() async {
    await SharePlus.instance
        .share(ShareParams(text: textoCompartirApp, subject: 'Spark Point'));
  }

  Future<void> eliminarCuenta() async {
    final ok = await confirmar(
      context,
      titulo: 'Eliminar cuenta',
      texto:
          'Se borrarán tu cuenta y todas tus carpetas y moodboards. No se puede deshacer.',
      accion: 'Eliminar cuenta',
    );
    if (!ok || !mounted) return;

    Almacen.eliminarCuenta();
    irALogin();
  }

  Widget dato(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta, style: Theme.of(context).textTheme.bodyMedium),
          Text(valor, style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }

  Widget accion(IconData icono, String texto, VoidCallback alTocar,
      {Color? color}) {
    return ListTile(
      leading: Icon(icono, color: color ?? AppColors.amarillo),
      title: Text(texto, style: TextStyle(color: color)),
      trailing: const Icon(Icons.chevron_right),
      onTap: alTocar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = usuario;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Perfil', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.superficie,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.amarillo,
                  child: Text(
                    u.nombre.isEmpty ? '?' : u.nombre[0].toUpperCase(),
                    style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.black),
                  ),
                ),
                const SizedBox(height: 12),
                Text('@${u.nombre}',
                    style: Theme.of(context).textTheme.titleLarge),
                Text(u.correo, style: Theme.of(context).textTheme.bodyMedium),
                const Divider(height: 28),
                dato('Carpetas', '${Almacen.carpetas.length}'),
                dato('Moodboards', '${Almacen.totalMoodboards}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          accion(Icons.mail_outline, 'Cambiar correo', editarCorreo),
          accion(Icons.lock_outline, 'Cambiar contraseña', cambiarClave),
          accion(Icons.key, 'Código de recuperación', generarCodigo),
          accion(Icons.logout, 'Cerrar sesión', cerrarSesion),
          accion(Icons.share, 'Compartir Spark Point', compartirApp),
          accion(Icons.privacy_tip_outlined, 'Política de privacidad',
              () => abrirLegal('Política de privacidad', politicaPrivacidad)),
          accion(Icons.description_outlined, 'Términos de uso',
              () => abrirLegal('Términos de uso', terminosUso)),
          accion(Icons.security, 'Seguridad',
              () => abrirLegal('Seguridad', seguridadApp)),
          const Divider(),
          accion(Icons.delete_forever, 'Eliminar cuenta', eliminarCuenta,
              color: Colors.redAccent),
        ],
      ),
    );
  }
}