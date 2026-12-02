import 'package:flutter/material.dart';
import 'data/almacen.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Almacen.cargar();
  runApp(const SparkPointApp());
}

class SparkPointApp extends StatelessWidget {
  const SparkPointApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spark Point',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.oscuro,
      home: Almacen.usuarioActual != null
          ? const MainShell()
          : const LoginScreen(),
    );
  }
}