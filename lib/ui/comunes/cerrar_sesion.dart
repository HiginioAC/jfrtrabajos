import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';

/// Pide confirmación y regresa a Iniciar sesión.
Future<void> confirmarCerrarSesion(BuildContext context) async {
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.logout_rounded, color: JfrColores.medianoche),
      title: const Text('¿Cerrar sesión?'),
      content: const Text(
        'Para volver a entrar usa tu huella o tu celular y contraseña.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Seguir aquí'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Cerrar sesión'),
        ),
      ],
    ),
  );
  if (confirmado == true && context.mounted) context.go(Rutas.entrar);
}
