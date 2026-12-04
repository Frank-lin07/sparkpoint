# Spark Point

**Tu punto de partida creativo.**

App móvil para Android, hecha con Flutter, que genera un moodboard base
(paleta, palabras clave, tipografías y texturas) a partir de un tema y un
estilo visual, y permite guardarlo en carpetas por proyecto y compartirlo.

**Autor:** Franklin Grisales Castrillón · Diseño Crossmedia · UCC
**Versión:** 1.0.0

## Problema

Al iniciar un proyecto, el diseñador pierde mucho tiempo buscando
inspiración, paletas y tipografías, lo que retrasa el arranque y genera
propuestas poco definidas.

## Descarga e instalación

- **Descarga:** https://franklin-gc.netlify.app/proyectos.html#caso-6
- **Copia de respaldo:** sección *Releases* de este repositorio.

1. Descarga el archivo `SparkPoint_v1.0.0.apk` en tu celular Android.
2. Ábrelo. Si Android lo pide, permite instalar desde esa fuente.
3. Si aparece el aviso de Play Protect, elige *Instalar de todos modos*.
4. Abre **Spark Point** y regístrate.

La app no está en Google Play, por eso la instalación es manual.

## Funcionalidades

| Funcionalidad | Descripción |
|---|---|
| Cuentas | Registro, inicio de sesión con validaciones y sesión persistente |
| Consentimiento | Casilla obligatoria al registrarse, con política de privacidad y términos |
| Recuperar contraseña | Código de recuperación generado al registrarse |
| Generar moodboard | Tema + 13 estilos visuales |
| Regenerar | Nueva variación con el mismo tema y estilo |
| Carpetas | Crear, abrir, renombrar y eliminar; buscar por nombre, tema o estilo |
| Moodboards guardados | Ver y eliminar |
| Compartir | Hoja de compartir del sistema (WhatsApp, correo, redes) y copiar texto |
| Perfil | Cambiar correo y contraseña, cerrar sesión, eliminar cuenta y compartir la app |
| Información legal | Privacidad, términos de uso y seguridad dentro de la app |

## Cómo usarla

1. Regístrate y guarda tu código de recuperación.
2. En **Crear**, escribe un tema y elige un estilo.
3. Revisa el resultado y, si no te convence, regenéralo.
4. Guárdalo en una carpeta nueva o existente.
5. Desde **Carpetas** puedes abrirlo, compartirlo o eliminarlo.

## Capturas

| | | |
|---|---|---|
| ![Login](capturas/01-login.png) | ![Home](capturas/02-home.png) | ![Crear](capturas/03-crear.png) |
| ![Resultado](capturas/04-resultado.png) | ![Carpetas](capturas/05-carpetas.png) | ![Perfil](capturas/07-perfil.png) |

## Datos, privacidad y seguridad

- Todos los datos se guardan **solo en el dispositivo**. La app no usa
  servidores propios ni servicios externos y no solicita permisos
  sensibles (cámara, ubicación, contactos o archivos).
- Las contraseñas y los códigos de recuperación se almacenan como hash
  SHA-256, no en texto plano.
- El usuario puede eliminar su cuenta y todo su contenido desde el Perfil.
- No hay llaves, tokens ni credenciales en el repositorio.

**Limitaciones declaradas:**
- Al no haber servidor, las cuentas no se sincronizan entre dispositivos y
  los datos se pierden si se desinstala la app.
- La recuperación de contraseña usa un código y no un correo, porque enviar
  correos requiere un servidor. Mejora futura: Firebase Authentication.
- Compartir un moodboard con otros usuarios de la app queda como mejora
  futura (requiere servidor).

## Tecnologías

Flutter y Dart · `shared_preferences` (almacenamiento local) · `crypto`
(hash SHA-256) · `share_plus` (compartir) · `flutter_launcher_icons`.

## Estructura

```
lib/
├── main.dart               Arranque y tema
├── theme/                  Colores y tema (Design System)
├── models/                 Estilo y Moodboard
├── data/                   Almacén local y textos legales
├── screens/                Pantallas de la app
└── widgets/                Logo, diálogos y hoja de compartir
```

## Cómo ejecutar el proyecto

```
flutter pub get
flutter run
```

Para generar la APK: `flutter build apk --release`.

## Diseño

Prototipo de alta fidelidad en Figma (Procesos App):
(https://www.figma.com/design/KR9FMCJit22rtqfAtdTztt/SparkPoint-Momento-2?t=QlqbA9WAfCXIcy6T-1)