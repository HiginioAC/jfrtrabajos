/// Validadores reutilizables de formularios. Los mensajes nunca culpan
/// al usuario: dicen qué falta y cómo corregirlo.
abstract final class Validar {
  static String? Function(String?) requerido(String que) =>
      (v) => (v == null || v.trim().isEmpty) ? 'Escribe $que.' : null;

  static String? nombre(String? v) {
    if (v == null || v.trim().isEmpty) return 'Escribe tu nombre.';
    if (v.trim().length < 3) return 'El nombre debe tener al menos 3 letras.';
    return null;
  }

  static String? celular(String? v) {
    final limpio = (v ?? '').replaceAll(RegExp(r'\D'), '');
    if (limpio.isEmpty) return 'Escribe tu número de celular.';
    if (limpio.length != 10) return 'El celular debe tener 10 dígitos.';
    return null;
  }

  static String? correoOpcional(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final valido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return valido ? null : 'Revisa el correo, por ejemplo: nombre@correo.com';
  }

  static String? contrasena(String? v) {
    if (v == null || v.isEmpty) return 'Escribe una contraseña.';
    if (v.length < 6) return 'Usa al menos 6 caracteres.';
    return null;
  }
}
