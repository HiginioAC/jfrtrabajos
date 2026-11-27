import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Por qué no se pudo obtener la ubicación.
enum ProblemaUbicacion {
  gpsApagado,
  permisoNegado,
  permisoNegadoSiempre,
  error,
}

/// Sensor de ubicación (GPS) con `geolocator`.
///
/// Pide el permiso solo cuando el usuario toca "Ver las más cercanas",
/// nunca al abrir la app.
abstract final class Ubicacion {
  /// Devuelve `(latitud, longitud)` o el problema que lo impidió.
  static Future<({double latitud, double longitud})?> actual({
    void Function(ProblemaUbicacion problema)? alFallar,
  }) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      alFallar?.call(ProblemaUbicacion.gpsApagado);
      return null;
    }

    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.denied) {
      alFallar?.call(ProblemaUbicacion.permisoNegado);
      return null;
    }
    if (permiso == LocationPermission.deniedForever) {
      alFallar?.call(ProblemaUbicacion.permisoNegadoSiempre);
      return null;
    }

    try {
      final posicion = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return (latitud: posicion.latitude, longitud: posicion.longitude);
    } on TimeoutException {
      final ultima = await Geolocator.getLastKnownPosition();
      if (ultima != null) {
        return (latitud: ultima.latitude, longitud: ultima.longitude);
      }
      alFallar?.call(ProblemaUbicacion.error);
      return null;
    } on Exception {
      alFallar?.call(ProblemaUbicacion.error);
      return null;
    }
  }

  static double distanciaKm(
    double latitud1,
    double longitud1,
    double latitud2,
    double longitud2,
  ) =>
      Geolocator.distanceBetween(latitud1, longitud1, latitud2, longitud2) /
      1000;

  static Future<bool> abrirAjustes() => Geolocator.openAppSettings();
}
