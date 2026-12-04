import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/moodboard.dart';
import 'dart:math';

class Usuario {
  final String nombre;
  String correo;
  String claveHash;
  String? codigoHash;

  /// Recibe la contraseña en texto y la guarda convertida en hash.
  Usuario(this.nombre, this.correo, String clave) : claveHash = _hash(clave);

  Usuario._(this.nombre, this.correo, this.claveHash, this.codigoHash);

  static String _hash(String texto) =>
      sha256.convert(utf8.encode(texto)).toString();

  bool claveCorrecta(String clave) => claveHash == _hash(clave);

  void cambiarClave(String clave) {
    claveHash = _hash(clave);
  }

  /// Crea un código nuevo (ej. K7M2-9QXA), guarda solo su hash y lo devuelve.
  String asignarCodigo() {
    const letras = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // sin 0, O, 1, I
    final azar = Random.secure();
    final bruto =
        List.generate(8, (_) => letras[azar.nextInt(letras.length)]).join();
    codigoHash = _hash(bruto);
    return '${bruto.substring(0, 4)}-${bruto.substring(4)}';
  }

  bool codigoCorrecto(String codigo) {
    if (codigoHash == null) return false;
    final limpio = codigo.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    return codigoHash == _hash(limpio);
  }

  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'correo': correo,
        'claveHash': claveHash,
        'codigoHash': codigoHash,
      };

  factory Usuario.fromJson(Map<String, dynamic> j) => Usuario._(
        j['nombre'] as String,
        j['correo'] as String,
        j['claveHash'] as String,
        j['codigoHash'] as String?,
      );
}

class Carpeta {
  String nombre;
  final String dueno;
  final List<Moodboard> moodboards;

  Carpeta(this.nombre, this.dueno, [List<Moodboard>? iniciales])
      : moodboards = iniciales ?? [];

  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'dueno': dueno,
        'moodboards': moodboards.map((m) => m.toJson()).toList(),
      };

  factory Carpeta.fromJson(Map<String, dynamic> j) => Carpeta(
        j['nombre'] as String,
        j['dueno'] as String,
        (j['moodboards'] as List)
            .map((m) => Moodboard.fromJson(m as Map<String, dynamic>))
            .toList(),
      );
}

/// Almacén con persistencia: guarda usuarios, carpetas y la sesión
/// en el dispositivo con shared_preferences.
class Almacen {
  static final List<Usuario> usuarios = [];
  static final List<Carpeta> _todas = [];
  static Usuario? _actual;

  static Usuario? get usuarioActual => _actual;

  static set usuarioActual(Usuario? u) {
    _actual = u;
    guardarTodo();
  }

  /// Solo las carpetas del usuario que tiene la sesión abierta.
  static List<Carpeta> get carpetas =>
      _todas.where((c) => c.dueno == _actual?.nombre).toList();

  static Future<void> cargar() async {
    final p = await SharedPreferences.getInstance();
    usuarios.clear();
    _todas.clear();

    try {
      final u = p.getString('usuarios');
      if (u != null) {
        usuarios.addAll((jsonDecode(u) as List)
            .map((e) => Usuario.fromJson(e as Map<String, dynamic>)));
      }
      final c = p.getString('carpetas');
      if (c != null) {
        _todas.addAll((jsonDecode(c) as List)
            .map((e) => Carpeta.fromJson(e as Map<String, dynamic>)));
      }
    } catch (_) {
      // Si los datos guardados están dañados, se empieza de cero.
      usuarios.clear();
      _todas.clear();
    }

    // Cuenta de demostración, solo si aún no existe ningún usuario.
    if (usuarios.isEmpty) {
      usuarios.add(Usuario('franklin', 'franklin@sparkpoint.com', '123456'));
    }

    final sesion = p.getString('sesion');
    if (sesion != null) {
      for (final u in usuarios) {
        if (u.nombre == sesion) {
          _actual = u;
        }
      }
    }
  }

  static Future<void> guardarTodo() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        'usuarios', jsonEncode(usuarios.map((u) => u.toJson()).toList()));
    await p.setString(
        'carpetas', jsonEncode(_todas.map((c) => c.toJson()).toList()));
    if (_actual == null) {
      await p.remove('sesion');
    } else {
      await p.setString('sesion', _actual!.nombre);
    }
  }

  // ---------- Usuarios ----------

    static bool correoEnUso(String correo) {
    return usuarios.any((u) =>
        u != _actual && u.correo.toLowerCase() == correo.toLowerCase());
  }

  static void cambiarCorreo(String correo) {
    _actual?.correo = correo;
    guardarTodo();
  }

  static void cambiarClave(String nueva) {
    _actual?.cambiarClave(nueva);
    guardarTodo();
  }

  /// Elimina la cuenta actual con todas sus carpetas y cierra la sesión.
  static void eliminarCuenta() {
    final u = _actual;
    if (u == null) return;
    _todas.removeWhere((c) => c.dueno == u.nombre);
    usuarios.remove(u);
    _actual = null;
    guardarTodo();
  }

  static int get totalMoodboards =>
      carpetas.fold(0, (suma, c) => suma + c.moodboards.length);

  static bool usuarioExiste(String nombre, String correo) {
    return usuarios.any((u) =>
        u.nombre.toLowerCase() == nombre.toLowerCase() ||
        u.correo.toLowerCase() == correo.toLowerCase());
  }

  static void registrarUsuario(Usuario u) {
    usuarios.add(u);
    guardarTodo();
  }

  /// Devuelve el usuario si las credenciales son correctas, o null.
  static Usuario? iniciarSesion(String identificador, String clave) {
    for (final u in usuarios) {
      final coincide =
          u.nombre.toLowerCase() == identificador.toLowerCase() ||
              u.correo.toLowerCase() == identificador.toLowerCase();
      if (coincide && u.claveCorrecta(clave)) {
        return u;
      }
    }
    return null;
  }

  static void cerrarSesion() {
    usuarioActual = null;
  }

  static Usuario? buscarUsuario(String nombre) {
    for (final u in usuarios) {
      if (u.nombre.toLowerCase() == nombre.toLowerCase()) return u;
    }
    return null;
  }

  static void guardarCambios() {
    guardarTodo();
  }

  // ---------- Carpetas ----------

  static bool existe(String nombre) {
    return carpetas
        .any((c) => c.nombre.toLowerCase() == nombre.toLowerCase());
  }

  static void crearCarpeta(String nombre) {
    _todas.add(Carpeta(nombre, _actual?.nombre ?? ''));
    guardarTodo();
  }

  static void guardar(Moodboard m, Carpeta destino) {
    destino.moodboards.add(m);
    guardarTodo();
  }

  static void renombrarCarpeta(Carpeta c, String nuevoNombre) {
    c.nombre = nuevoNombre;
    guardarTodo();
  }

  static void eliminarCarpeta(Carpeta c) {
    _todas.remove(c);
    guardarTodo();
  }

  static void eliminarMoodboard(Carpeta c, Moodboard m) {
    c.moodboards.remove(m);
    guardarTodo();
  }
}