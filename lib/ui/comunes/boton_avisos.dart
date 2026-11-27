import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../data/almacen.dart';

/// Campana del AppBar del empleador con el número de avisos sin leer.
class BotonAvisos extends StatelessWidget {
  const BotonAvisos({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Almacen.instancia,
      builder: (context, _) {
        final sinLeer = Almacen.instancia.avisosSinLeer;
        return IconButton(
          tooltip: sinLeer > 0 ? 'Avisos, $sinLeer sin leer' : 'Avisos',
          onPressed: () => context.push(Rutas.eAvisos),
          icon: Badge.count(
            count: sinLeer,
            isLabelVisible: sinLeer > 0,
            backgroundColor: JfrColores.error,
            textColor: JfrColores.blanco,
            child: const Icon(Icons.notifications_outlined),
          ),
        );
      },
    );
  }
}
