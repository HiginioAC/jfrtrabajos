# JFRTrabajos · app móvil (Flutter)

App Android de **JFRTrabajos**, plataforma que conecta a trabajadores de oficios
(albañilería, limpieza, mudanzas, jardinería, pintura, eventos) con personas y
negocios que necesitan contratarlos por día.

Proyecto integrador · 4.º cuatrimestre · Universidad Tecnológica de la Selva.

## Tecnologías

- Flutter / Dart (Material 3), navegación con `go_router`.
- Base de datos local **SQLite** con `sqflite` (`lib/data/bd/base_datos.dart`).
- Sensores: **cámara** (`image_picker`), **GPS** (`geolocator`) y **huella**
  (`local_auth`).
- Seguridad: sesión cifrada con `flutter_secure_storage` (Android Keystore),
  acceso biométrico, consultas SQL con parámetros, validación de formularios y
  respaldo automático de Android desactivado.
- Multimedia: imágenes (`assets/imagenes`), sonido de confirmación con
  `audioplayers` (`assets/sonidos`), fotos de la cámara y tipografías con
  `google_fonts`.

## Estructura

```
lib/
  main.dart                 abre la BD y arranca la app
  core/                     tema, rutas y widgets reutilizables
  data/
    modelos.dart            clases del dominio
    almacen.dart            estado de la app (lee y guarda en SQLite)
    bd/base_datos.dart      esquema SQLite y consultas
    mock.dart               datos de ejemplo para la primera carga
  servicios/
    camara.dart             foto de perfil (image_picker)
    ubicacion.dart          GPS y distancias (geolocator)
    seguridad.dart          huella (local_auth) + sesión cifrada
    sonidos.dart            audio de confirmación (audioplayers)
  ui/                       pantallas de trabajador, empleador y comunes
assets/
  imagenes/  sonidos/
```

## Cómo correrla

```bash
flutter pub get
flutter run
```

Requiere Flutter 3.x y un dispositivo o emulador Android (minSdk 24).
