import 'package:flutter/material.dart';
import '../data/almacen.dart';
import '../theme/app_colors.dart';
import '../widgets/dialogos.dart';

class RecuperarScreen extends StatefulWidget {
  const RecuperarScreen({super.key});

  @override
  State<RecuperarScreen> createState() => _RecuperarScreenState();
}

class _RecuperarScreenState extends State<RecuperarScreen> {
  final usuarioCtrl = TextEditingController();
  final codigoCtrl = TextEditingController();
  final nuevaCtrl = TextEditingController();
  final repetirCtrl = TextEditingController();
  String? error;

  @override
  void dispose() {
    usuarioCtrl.dispose();
    codigoCtrl.dispose();
    nuevaCtrl.dispose();
    repetirCtrl.dispose();
    super.dispose();
  }

  Widget campo(String etiqueta, TextEditingController ctrl,
      {bool clave = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          TextField(controller: ctrl, obscureText: clave),
        ],
      ),
    );
  }

  Future<void> restablecer() async {
    final u = Almacen.buscarUsuario(usuarioCtrl.text.trim());

    // Mismo mensaje si falla el usuario o el código, para no dar pistas.
    if (u == null || !u.codigoCorrecto(codigoCtrl.text)) {
      setState(() => error = 'Usuario o código incorrecto.');
      return;
    }
    if (nuevaCtrl.text.length < 6) {
      setState(() => error = 'La contraseña debe tener mínimo 6 caracteres.');
      return;
    }
    if (nuevaCtrl.text != repetirCtrl.text) {
      setState(() => error = 'Las contraseñas no coinciden.');
      return;
    }

    u.cambiarClave(nuevaCtrl.text);
    final nuevoCodigo = u.asignarCodigo(); // el código es de un solo uso
    Almacen.guardarCambios();

    await mostrarCodigo(context, nuevoCodigo);
    if (!mounted) return;

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Contraseña actualizada. Ya puedes entrar.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.fondo,
        title: const Text('Recuperar contraseña'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Escribe tu usuario y el código que recibiste al registrarte.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  campo('Usuario', usuarioCtrl),
                  campo('Código de recuperación', codigoCtrl),
                  campo('Contraseña nueva', nuevaCtrl, clave: true),
                  campo('Repite la contraseña', repetirCtrl, clave: true),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(error!,
                          style: const TextStyle(color: Colors.redAccent)),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: restablecer,
                      child: const Text('Cambiar contraseña'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}