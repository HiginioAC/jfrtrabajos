import 'package:flutter/material.dart';

import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/modelos.dart';

/// Abre la hoja inferior para confirmar la postulación.
/// Devuelve `true` si el trabajador la envió.
Future<bool?> mostrarConfirmarPostulacion(
  BuildContext context,
  Vacante vacante,
) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _ConfirmarPostulacionHoja(vacante: vacante),
  );
}

class _ConfirmarPostulacionHoja extends StatelessWidget {
  const _ConfirmarPostulacionHoja({required this.vacante});

  final Vacante vacante;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          JfrMedidas.e24,
          0,
          JfrMedidas.e24,
          JfrMedidas.e24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Confirmar postulación', style: textos.titleLarge),
            const SizedBox(height: JfrMedidas.e16),
            Container(
              padding: const EdgeInsets.all(JfrMedidas.e16),
              decoration: BoxDecoration(
                color: JfrColores.blanco,
                borderRadius: BorderRadius.circular(JfrMedidas.radioTarjeta),
                border: Border.all(color: JfrColores.lineaSuave),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vacante.titulo, style: textos.titleMedium),
                  const SizedBox(height: JfrMedidas.e4),
                  Text(
                    vacante.empleador,
                    style: textos.bodyMedium?.copyWith(
                      color: JfrColores.indigo,
                    ),
                  ),
                  const SizedBox(height: JfrMedidas.e12),
                  Row(
                    children: [
                      const Icon(
                        Icons.event_outlined,
                        size: 18,
                        color: JfrColores.indigo,
                      ),
                      const SizedBox(width: JfrMedidas.e8),
                      Expanded(
                        child: Text(
                          '${vacante.fecha} · ${vacante.horario}',
                          style: textos.bodyMedium,
                        ),
                      ),
                      PildoraPago(
                        pago: vacante.pago,
                        periodo: vacante.periodoPago,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: JfrMedidas.e16),
            const CampoTexto(
              etiqueta: 'Mensaje para el empleador (opcional)',
              pista: 'Ej. Tengo 3 años de experiencia en obra.',
              lineas: 3,
            ),
            const SizedBox(height: JfrMedidas.e12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: JfrColores.indigo,
                ),
                const SizedBox(width: JfrMedidas.e8),
                Expanded(
                  child: Text(
                    'El empleador verá tu nombre, oficio y calificación. '
                    'Si te acepta, podrá llamarte o escribirte por WhatsApp.',
                    style: textos.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: JfrMedidas.e24),
            BotonSello(
              texto: 'Enviar postulación',
              icono: Icons.send_rounded,
              alPresionar: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: JfrMedidas.e8),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}
