import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';

/// Pantalla de arranque: logo sobre fondo oscuro durante 1.5 s.
class ArranquePage extends StatefulWidget {
  const ArranquePage({super.key});

  @override
  State<ArranquePage> createState() => _ArranquePageState();
}

class _ArranquePageState extends State<ArranquePage> {
  Timer? _temporizador;

  @override
  void initState() {
    super.initState();
    _temporizador = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) context.go(Rutas.entrar);
    });
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final sinAnimar = MediaQuery.disableAnimationsOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: JfrColores.medianocheProfundo,
        body: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: sinAnimar ? 1 : 0, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutBack,
            builder: (context, t, child) => Opacity(
              opacity: t.clamp(0, 1),
              child: Transform.scale(scale: 0.85 + 0.15 * t, child: child),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LogoJfr(tamano: 120),
                const SizedBox(height: JfrMedidas.e24),
                Text(
                  'JFRTrabajos',
                  style: textos.headlineMedium?.copyWith(
                    color: JfrColores.crema,
                  ),
                ),
                const SizedBox(height: JfrMedidas.e8),
                Text(
                  'Trabajo por día, cerca de ti',
                  style: textos.bodyLarge?.copyWith(color: JfrColores.crema),
                ),
                const SizedBox(height: JfrMedidas.e32),
                const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: JfrColores.oro,
                    semanticsLabel: 'Cargando',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
