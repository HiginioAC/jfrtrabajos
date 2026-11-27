import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../data/almacen.dart';

/// Recursos de audio de la app (`assets/sonidos/`) con `audioplayers`.
/// Respetan las preferencias "Sonido" y "Vibración" de Avisos al celular.
abstract final class Sonidos {
  static final _reproductor = AudioPlayer();

  static Future<void> postulacionEnviada() async {
    final almacen = Almacen.instancia;
    if (almacen.preferencia('vibracion')) {
      await HapticFeedback.mediumImpact();
    }
    if (!almacen.preferencia('sonido') || almacen.preferencia('silencio')) {
      return;
    }
    try {
      await _reproductor.play(
        AssetSource('sonidos/postulacion_enviada.wav'),
        volume: 0.8,
      );
    } on Exception {
      // Si el audio falla, la postulación ya quedó guardada.
    }
  }
}
