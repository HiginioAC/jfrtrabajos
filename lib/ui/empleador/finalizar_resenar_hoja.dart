import 'package:flutter/material.dart';

import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/modelos.dart';

/// Abre la hoja para finalizar un trabajo y reseñar al trabajador.
/// Devuelve `true` si se finalizó.
Future<bool?> mostrarFinalizarResenar(
  BuildContext context,
  TrabajoEnCurso trabajo,
) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _FinalizarResenarHoja(trabajo: trabajo),
  );
}

class _FinalizarResenarHoja extends StatefulWidget {
  const _FinalizarResenarHoja({required this.trabajo});

  final TrabajoEnCurso trabajo;

  @override
  State<_FinalizarResenarHoja> createState() => _FinalizarResenarHojaState();
}

class _FinalizarResenarHojaState extends State<_FinalizarResenarHoja> {
  static const _textos = [
    '',
    'Malo',
    'Regular',
    'Bueno',
    'Muy bueno',
    'Excelente',
  ];
  static const _etiquetas = [
    'Puntual',
    'Trabajo limpio',
    'Buena actitud',
    'Lo recomiendo',
  ];

  var _estrellas = 0;
  final _elegidas = <String>{};
  var _pagado = false;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final trabajo = widget.trabajo;
    final nombre = trabajo.trabajador.split(' ').first;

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
            Text('Finalizar y reseñar', style: textos.titleLarge),
            const SizedBox(height: JfrMedidas.e4),
            Text(trabajo.vacante.titulo, style: textos.bodyMedium),
            const SizedBox(height: JfrMedidas.e24),
            Text(
              '¿Cómo trabajó $nombre?',
              style: textos.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: JfrMedidas.e8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: '$i de 5 estrellas',
                    isSelected: i <= _estrellas,
                    iconSize: 36,
                    onPressed: () => setState(() => _estrellas = i),
                    icon: const Icon(
                      Icons.star_outline_rounded,
                      color: JfrColores.pizarra,
                    ),
                    selectedIcon: const Icon(
                      Icons.star_rounded,
                      color: JfrColores.medianoche,
                    ),
                  ),
              ],
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: Text(
                _estrellas == 0 ? 'Toca una estrella' : _textos[_estrellas],
                key: ValueKey(_estrellas),
                style: textos.bodyMedium?.copyWith(
                  color: JfrColores.medianoche,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: JfrMedidas.e16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: JfrMedidas.e8,
              children: [
                for (final e in _etiquetas)
                  FilterChip(
                    label: Text(e),
                    selected: _elegidas.contains(e),
                    onSelected: (v) => setState(
                      () => v ? _elegidas.add(e) : _elegidas.remove(e),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: JfrMedidas.e16),
            const CampoTexto(
              etiqueta: 'Comentario (opcional)',
              pista: 'Lo que otros empleadores deberían saber.',
              lineas: 3,
            ),
            const SizedBox(height: JfrMedidas.e8),
            CheckboxListTile(
              value: _pagado,
              onChanged: (v) => setState(() => _pagado = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              activeColor: JfrColores.medianoche,
              checkColor: JfrColores.oro,
              side: const BorderSide(color: JfrColores.pizarra, width: 2),
              title: Text(
                'Ya le pagué ${formatearPago(trabajo.vacante.pago)} a $nombre',
                style: textos.bodyMedium,
              ),
            ),
            const SizedBox(height: JfrMedidas.e16),
            BotonSello(
              texto: 'Finalizar trabajo',
              icono: Icons.task_alt_rounded,
              alPresionar: _estrellas > 0 && _pagado
                  ? () => Navigator.pop(context, true)
                  : null,
            ),
            if (_estrellas == 0 || !_pagado)
              Padding(
                padding: const EdgeInsets.only(top: JfrMedidas.e8),
                child: Text(
                  'Califica y confirma el pago para finalizar.',
                  style: textos.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
