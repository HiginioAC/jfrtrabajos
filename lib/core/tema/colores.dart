import 'package:flutter/material.dart';

/// Paleta oficial de JFRTrabajos (guía de estilo).
abstract final class JfrColores {
  /// Texto de títulos, barra inferior activa, sello.
  static const medianoche = Color(0xFF111844);

  /// Fondos oscuros (arranque, cabecera del inicio).
  static const medianocheProfundo = Color(0xFF0B1030);

  /// Texto secundario, botón secundario.
  static const indigo = Color(0xFF4B5694);

  /// Chips.
  static const indigoSuave = Color(0xFFE3E6F3);

  /// Bordes y deshabilitados (nunca texto).
  static const pizarra = Color(0xFF7288AE);

  /// Texto sobre oscuro.
  static const crema = Color(0xFFEAE0CF);

  /// Fondo de pantalla.
  static const cremaClaro = Color(0xFFF5EFE4);

  /// Botón principal, pestaña activa.
  static const oro = Color(0xFFEAD292);

  /// Avisos no leídos, invitaciones.
  static const oroSuave = Color(0xFFF7EDCF);

  /// Texto general.
  static const texto = Color(0xFF4B4038);

  /// Bordes de tarjetas y campos.
  static const lineaSuave = Color(0xFFDED3C0);

  /// Tarjetas, campos, barra inferior.
  static const blanco = Color(0xFFFFFFFF);

  // Estados (texto / fondo). Siempre se acompañan de ícono.
  static const exito = Color(0xFF1E6B3A);
  static const exitoFondo = Color(0xFFDCEFD9);
  static const error = Color(0xFFA3261F);
  static const errorFondo = Color(0xFFF6DAD6);
  static const pendiente = Color(0xFF7A4E00);
  static const pendienteFondo = Color(0xFFF7E7C1);
  static const neutro = Color(0xFF55524C);
  static const neutroFondo = Color(0xFFE6E1D8);
}
