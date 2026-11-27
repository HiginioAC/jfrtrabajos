import 'package:flutter/material.dart';

import '../tema/colores.dart';
import '../tema/tema.dart';

/// Mensaje para listas vacías, con una acción opcional.
class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.mensaje,
    this.textoAccion,
    this.alPresionar,
  });

  final IconData icono;
  final String titulo;
  final String mensaje;
  final String? textoAccion;
  final VoidCallback? alPresionar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: JfrMedidas.e32,
        vertical: JfrMedidas.e32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: JfrColores.indigoSuave,
              shape: BoxShape.circle,
            ),
            child: Icon(icono, size: 30, color: JfrColores.medianoche),
          ),
          const SizedBox(height: JfrMedidas.e16),
          Text(titulo, style: textos.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: JfrMedidas.e8),
          Text(mensaje, style: textos.bodyMedium, textAlign: TextAlign.center),
          if (textoAccion != null) ...[
            const SizedBox(height: JfrMedidas.e16),
            OutlinedButton(onPressed: alPresionar, child: Text(textoAccion!)),
          ],
        ],
      ),
    );
  }
}
