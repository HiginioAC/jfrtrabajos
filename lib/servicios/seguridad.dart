import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import '../data/modelos.dart';

/// Resultado de pedir la huella al usuario.
enum ResultadoHuella { aceptada, cancelada, sinSensor, bloqueada, error }

/// Mecanismos de seguridad del lado del teléfono:
///
/// * La sesión (token, rol y fecha) se guarda **cifrada** con
///   `flutter_secure_storage`, que usa el Android Keystore. Nunca se
///   guarda en SQLite ni en texto plano.
/// * Para volver a entrar se puede usar la **huella** con `local_auth`
///   (sensor biométrico del teléfono).
/// * El token se genera con `Random.secure()` (generador criptográfico).
///   Cuando exista la API de Laravel se guardará aquí el token de Sanctum.
abstract final class Seguridad {
  static final _cifrado = FlutterSecureStorage();
  static final _auth = LocalAuthentication();

  static const _claveToken = 'jfr_token';
  static const _claveRol = 'jfr_rol';
  static const _claveInicio = 'jfr_inicio';

  // ------------------------------------------------------- Sesión cifrada

  static Future<void> guardarSesion(Rol rol) async {
    await _cifrado.write(key: _claveToken, value: _tokenAleatorio());
    await _cifrado.write(key: _claveRol, value: rol.name);
    await _cifrado.write(
      key: _claveInicio,
      value: DateTime.now().toIso8601String(),
    );
  }

  static Future<bool> haySesion() async =>
      (await _cifrado.read(key: _claveToken)) != null;

  static Future<Rol?> rolGuardado() async {
    final valor = await _cifrado.read(key: _claveRol);
    if (valor == null) return null;
    return Rol.values.asNameMap()[valor];
  }

  static Future<void> borrarSesion() => _cifrado.deleteAll();

  /// Datos de la sesión para mostrarlos (el token va enmascarado).
  static Future<Map<String, String>> resumen() async {
    final token = await _cifrado.read(key: _claveToken);
    return {
      'Token': token == null
          ? 'Sin sesión guardada'
          : '${token.substring(0, 6)}••••••••${token.substring(token.length - 4)}',
      'Rol': await _cifrado.read(key: _claveRol) ?? '—',
      'Inicio de sesión': await _cifrado.read(key: _claveInicio) ?? '—',
    };
  }

  static String _tokenAleatorio() {
    final generador = Random.secure();
    final bytes = List<int>.generate(32, (_) => generador.nextInt(256));
    return base64UrlEncode(bytes);
  }

  // --------------------------------------------------------------- Huella

  static Future<bool> huellaDisponible() async {
    try {
      final puede = await _auth.canCheckBiometrics;
      final soportado = await _auth.isDeviceSupported();
      if (!puede || !soportado) return false;
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }

  static Future<ResultadoHuella> pedirHuella(String motivo) async {
    try {
      final aceptada = await _auth.authenticate(
        localizedReason: motivo,
        biometricOnly: true,
      );
      return aceptada ? ResultadoHuella.aceptada : ResultadoHuella.cancelada;
    } on LocalAuthException catch (e) {
      if (e.code == LocalAuthExceptionCode.noBiometricHardware) {
        return ResultadoHuella.sinSensor;
      }
      if (e.code == LocalAuthExceptionCode.temporaryLockout ||
          e.code == LocalAuthExceptionCode.biometricLockout) {
        return ResultadoHuella.bloqueada;
      }
      return ResultadoHuella.error;
    } on PlatformException {
      return ResultadoHuella.error;
    }
  }
}
