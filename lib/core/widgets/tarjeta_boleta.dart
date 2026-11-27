import 'package:flutter/material.dart';

import '../../data/modelos.dart';
import '../tema/colores.dart';
import '../tema/tema.dart';

/// Tarjeta "boleta" de vacante: talón perforado a la izquierda,
/// chip de categoría, título, empleador, zona, puestos y pago.
class TarjetaBoleta extends StatelessWidget {
  const TarjetaBoleta({
    super.key,
    required this.vacante,
    this.alTocar,
    this.insignia,
    this.pie,
    this.distanciaKm,
  });

  final Vacante vacante;
  final VoidCallback? alTocar;

  /// Se muestra a la derecha del chip de categoría (p. ej. un estado).
  final Widget? insignia;

  /// Acciones debajo de la boleta, separadas por una línea.
  final Widget? pie;

  /// Distancia desde la ubicación del usuario (GPS), si se conoce.
  final double? distanciaKm;

  static String textoDistancia(double km) =>
      km < 1 ? 'a ${(km * 1000).round()} m' : 'a ${km.toStringAsFixed(1)} km';

  static const _anchoTalon = 28.0;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final secundario = textos.bodySmall?.copyWith(
      color: JfrColores.indigo,
      fontSize: 13,
    );

    final contenido = Semantics(
      button: alTocar != null,
      label:
          '${vacante.titulo}, ${vacante.empleador}, ${vacante.zona}, '
          'pago ${formatearPago(vacante.pago)} por ${vacante.periodoPago}',
      excludeSemantics: true,
      child: InkWell(
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            _anchoTalon + JfrMedidas.e16,
            JfrMedidas.e16,
            JfrMedidas.e16,
            JfrMedidas.e16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ChipCategoria(texto: vacante.categoria),
                  const Spacer(),
                  ?insignia,
                ],
              ),
              const SizedBox(height: JfrMedidas.e8),
              Text(vacante.titulo, style: textos.titleMedium),
              const SizedBox(height: JfrMedidas.e4),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      vacante.empleador,
                      style: textos.bodyMedium?.copyWith(
                        color: JfrColores.indigo,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (vacante.empleadorRevisado) ...[
                    const SizedBox(width: JfrMedidas.e8),
                    const SelloRevisado(),
                  ],
                ],
              ),
              const SizedBox(height: JfrMedidas.e12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: JfrMedidas.e12,
                      runSpacing: JfrMedidas.e4,
                      children: [
                        _Dato(
                          icono: Icons.place_outlined,
                          texto: vacante.zona,
                          estilo: secundario,
                        ),
                        if (distanciaKm != null)
                          _Dato(
                            icono: Icons.near_me_outlined,
                            texto: textoDistancia(distanciaKm!),
                            estilo: secundario?.copyWith(
                              color: JfrColores.medianoche,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        _Dato(
                          icono: Icons.group_outlined,
                          texto: vacante.puestos == 1
                              ? '1 puesto'
                              : '${vacante.puestos} puestos',
                          estilo: secundario,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: JfrMedidas.e8),
                  PildoraPago(pago: vacante.pago, periodo: vacante.periodoPago),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return Material(
      color: JfrColores.blanco,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(JfrMedidas.radioTarjeta),
        ),
        side: BorderSide(color: JfrColores.lineaSuave),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: const _TalonPainter(ancho: _anchoTalon),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            contenido,
            if (pie != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  _anchoTalon + JfrMedidas.e8,
                  0,
                  JfrMedidas.e8,
                  JfrMedidas.e4,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [const Divider(), pie!],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Chip pequeño de categoría (indigo suave).
class ChipCategoria extends StatelessWidget {
  const ChipCategoria({super.key, required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: JfrMedidas.e8 + 2,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: JfrColores.indigoSuave,
        borderRadius: BorderRadius.circular(JfrMedidas.radioPildora),
      ),
      child: Text(texto, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

/// Sello ✓ "revisado" junto al nombre del empleador.
class SelloRevisado extends StatelessWidget {
  const SelloRevisado({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 1, 8, 1),
      decoration: BoxDecoration(
        color: JfrColores.oroSuave,
        border: Border.all(color: JfrColores.medianoche, width: 1.5),
        borderRadius: BorderRadius.circular(JfrMedidas.radioPildora),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.verified_rounded,
            size: 14,
            color: JfrColores.medianoche,
          ),
          const SizedBox(width: 3),
          Text(
            'revisado',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Pago en píldora medianoche con texto oro.
class PildoraPago extends StatelessWidget {
  const PildoraPago({super.key, required this.pago, required this.periodo});

  final int pago;
  final String periodo;

  @override
  Widget build(BuildContext context) {
    final cifra = context.jfr.cifra;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: JfrMedidas.e12,
        vertical: JfrMedidas.e4 + 2,
      ),
      decoration: BoxDecoration(
        color: JfrColores.medianoche,
        borderRadius: BorderRadius.circular(JfrMedidas.radioPildora),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: formatearPago(pago)),
            TextSpan(
              text: ' /$periodo',
              style: cifra.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        style: cifra.copyWith(color: JfrColores.oro),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.texto, this.estilo});

  final IconData icono;
  final String texto;
  final TextStyle? estilo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 16, color: JfrColores.indigo),
        const SizedBox(width: JfrMedidas.e4),
        Text(texto, style: estilo),
      ],
    );
  }
}

/// Dibuja la columna de círculos perforados y la línea punteada del talón.
class _TalonPainter extends CustomPainter {
  const _TalonPainter({required this.ancho});

  final double ancho;

  static const _radio = 4.5;
  static const _paso = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    final centroX = ancho / 2;
    final relleno = Paint()..color = JfrColores.cremaClaro;
    final contorno = Paint()
      ..color = JfrColores.lineaSuave
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final cantidad = ((size.height - _paso) / _paso).floor() + 1;
    final inicio = (size.height - (cantidad - 1) * _paso) / 2;
    for (var i = 0; i < cantidad; i++) {
      final centro = Offset(centroX, inicio + i * _paso);
      canvas
        ..drawCircle(centro, _radio, relleno)
        ..drawCircle(centro, _radio, contorno);
    }

    final punteada = Paint()
      ..color = JfrColores.lineaSuave
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    const guion = 4.0;
    const espacio = 4.0;
    for (var y = 8.0; y < size.height - 8; y += guion + espacio) {
      canvas.drawLine(Offset(ancho, y), Offset(ancho, y + guion), punteada);
    }
  }

  @override
  bool shouldRepaint(covariant _TalonPainter oldDelegate) =>
      oldDelegate.ancho != ancho;
}
