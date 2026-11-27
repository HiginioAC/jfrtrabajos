import 'package:flutter/material.dart';

import '../../data/modelos.dart';
import '../tema/tema.dart';

/// Píldora de estado: siempre color + ícono + texto.
class InsigniaEstado extends StatelessWidget {
  const InsigniaEstado({
    super.key,
    required this.tipo,
    required this.texto,
    this.icono,
  });

  /// Insignia para el estado de una postulación.
  factory InsigniaEstado.postulacion(EstadoPostulacion estado, {Key? key}) {
    final (tipo, texto) = switch (estado) {
      EstadoPostulacion.pendiente => (TipoEstado.pendiente, 'Pendiente'),
      EstadoPostulacion.aceptada => (TipoEstado.exito, 'Aceptada'),
      EstadoPostulacion.rechazada => (TipoEstado.error, 'Rechazada'),
      EstadoPostulacion.retirada => (TipoEstado.neutro, 'Retirada'),
    };
    return InsigniaEstado(key: key, tipo: tipo, texto: texto);
  }

  final TipoEstado tipo;
  final String texto;

  /// Si no se indica, se usa el ícono por defecto del estado.
  final IconData? icono;

  static IconData iconoDe(TipoEstado tipo) => switch (tipo) {
    TipoEstado.exito => Icons.check_circle_rounded,
    TipoEstado.error => Icons.cancel_rounded,
    TipoEstado.pendiente => Icons.schedule_rounded,
    TipoEstado.neutro => Icons.remove_circle_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final estilo = context.jfr;
    final color = estilo.colorDe(tipo);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: JfrMedidas.e8 + 2,
        vertical: JfrMedidas.e4,
      ),
      decoration: BoxDecoration(
        color: estilo.fondoDe(tipo),
        borderRadius: BorderRadius.circular(JfrMedidas.radioPildora),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono ?? iconoDe(tipo), size: 16, color: color),
          const SizedBox(width: JfrMedidas.e4),
          Text(
            texto,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
