import 'package:flutter/material.dart';

import '../tema/colores.dart';

/// Logo de JFRTrabajos dibujado con [CustomPainter] sobre una base de 120×120.
class LogoJfr extends StatelessWidget {
  const LogoJfr({super.key, this.tamano = 40});

  final double tamano;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logo de JFRTrabajos',
      image: true,
      child: SizedBox.square(
        dimension: tamano,
        child: const CustomPaint(painter: _LogoPainter()),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Todas las coordenadas están en la base de 120×120 de la guía.
    canvas.scale(size.width / 120, size.height / 120);

    final cuadro = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 120, 120),
      const Radius.circular(26),
    );
    canvas.drawRRect(cuadro, Paint()..color = JfrColores.medianoche);

    final techo = Path()
      ..moveTo(24, 58)
      ..lineTo(60, 28)
      ..lineTo(96, 58);
    canvas.drawPath(
      techo,
      Paint()
        ..color = JfrColores.crema
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final oro = Paint()..color = JfrColores.oro;
    canvas.drawCircle(const Offset(60, 62), 10, oro);

    final hombros = Path()
      ..moveTo(36, 100)
      ..arcToPoint(const Offset(84, 100), radius: const Radius.circular(24))
      ..close();
    canvas.drawPath(hombros, oro);
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) => false;
}
