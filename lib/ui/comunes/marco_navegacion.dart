import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/colores.dart';
import '../../data/almacen.dart';

/// Un destino del menú inferior.
class Destino {
  const Destino(
    this.icono,
    this.iconoActivo,
    this.etiqueta, {
    this.conInsignia = false,
  });

  final IconData icono;
  final IconData iconoActivo;
  final String etiqueta;

  /// Muestra el número de avisos sin leer.
  final bool conInsignia;
}

/// Scaffold con el menú inferior de cada rol.
class MarcoNavegacion extends StatelessWidget {
  const MarcoNavegacion({
    super.key,
    required this.shell,
    required this.destinos,
  });

  final StatefulNavigationShell shell;
  final List<Destino> destinos;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: JfrColores.lineaSuave)),
        ),
        child: ListenableBuilder(
          listenable: Almacen.instancia,
          builder: (context, _) {
            final sinLeer = Almacen.instancia.avisosSinLeer;
            return NavigationBar(
              selectedIndex: shell.currentIndex,
              // Tocar la pestaña activa la regresa a su pantalla inicial.
              onDestinationSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: [
                for (final d in destinos)
                  NavigationDestination(
                    icon: _icono(d.icono, d.conInsignia, sinLeer),
                    selectedIcon: _icono(d.iconoActivo, d.conInsignia, sinLeer),
                    label: d.etiqueta,
                    tooltip: d.conInsignia && sinLeer > 0
                        ? '${d.etiqueta}, $sinLeer sin leer'
                        : d.etiqueta,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _icono(IconData icono, bool conInsignia, int sinLeer) {
    if (!conInsignia || sinLeer == 0) return Icon(icono);
    return Badge.count(
      count: sinLeer,
      backgroundColor: JfrColores.error,
      textColor: JfrColores.blanco,
      child: Icon(icono),
    );
  }
}

/// Contenedor de las ramas del [StatefulShellRoute]: conserva el estado
/// de cada pestaña y hace un fundido corto al cambiar entre ellas.
class RamasConFundido extends StatelessWidget {
  const RamasConFundido({super.key, required this.indice, required this.hijos});

  final int indice;
  final List<Widget> hijos;

  @override
  Widget build(BuildContext context) {
    final sinAnimar = MediaQuery.disableAnimationsOf(context);
    final duracion = sinAnimar
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < hijos.length; i++)
          _Rama(activa: i == indice, duracion: duracion, child: hijos[i]),
      ],
    );
  }
}

class _Rama extends StatelessWidget {
  const _Rama({
    required this.activa,
    required this.duracion,
    required this.child,
  });

  final bool activa;
  final Duration duracion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !activa,
      child: ExcludeFocus(
        excluding: !activa,
        child: ExcludeSemantics(
          excluding: !activa,
          // El fundido queda fuera de TickerMode para que la rama que se
          // oculta pueda terminar de animarse.
          child: AnimatedSlide(
            offset: activa ? Offset.zero : const Offset(0, 0.015),
            duration: duracion,
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: activa ? 1 : 0,
              duration: duracion,
              curve: Curves.easeOut,
              child: TickerMode(enabled: activa, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
