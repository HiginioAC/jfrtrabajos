import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/modelos.dart';
import '../comunes/boton_avisos.dart';

/// Mis vacantes del empleador, con botón flotante "Publicar vacante".
class MisVacantesPage extends StatelessWidget {
  const MisVacantesPage({super.key});

  Future<void> _actualizar(BuildContext context) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Vacantes actualizadas.')));
  }

  void _publicar(BuildContext context) {
    if (!Almacen.instancia.cuentaEnRevision) {
      context.push(Rutas.eNuevaVacante);
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Podrás publicar en cuanto aprobemos tu cuenta.'),
          action: SnackBarAction(
            label: 'Ver estado',
            onPressed: () => context.push(Rutas.eRevision),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final almacen = Almacen.instancia;
    final textos = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: almacen,
      builder: (context, _) {
        final abiertas = almacen.misVacantes
            .where((v) => v.estado == EstadoVacante.abierta)
            .toList();
        final cerradas = almacen.misVacantes
            .where((v) => v.estado == EstadoVacante.cerrada)
            .toList();

        return Scaffold(
          appBar: const BarraJfr(
            titulo: 'Mis vacantes',
            acciones: [BotonAvisos()],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _publicar(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Publicar vacante'),
          ),
          body: RefreshIndicator(
            onRefresh: () => _actualizar(context),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              // Espacio extra abajo para que el botón flotante no tape nada.
              padding: const EdgeInsets.fromLTRB(
                JfrMedidas.e16,
                JfrMedidas.e8,
                JfrMedidas.e16,
                96,
              ),
              children: [
                if (almacen.cuentaEnRevision) ...[
                  const _AvisoRevision(),
                  const SizedBox(height: JfrMedidas.e16),
                ],
                Row(
                  children: [
                    _Resumen(valor: '${abiertas.length}', etiqueta: 'Abiertas'),
                    const SizedBox(width: JfrMedidas.e12),
                    _Resumen(
                      valor: '${almacen.postulantesPendientes}',
                      etiqueta: 'Por revisar',
                    ),
                    const SizedBox(width: JfrMedidas.e12),
                    _Resumen(
                      valor: '${almacen.trabajos.length}',
                      etiqueta: 'En curso',
                    ),
                  ],
                ),
                const SizedBox(height: JfrMedidas.e24),
                Text('Abiertas', style: textos.titleLarge),
                const SizedBox(height: JfrMedidas.e12),
                if (abiertas.isEmpty)
                  EstadoVacio(
                    icono: Icons.work_outline_rounded,
                    titulo: 'No tienes vacantes abiertas',
                    mensaje: 'Publica una vacante y recibe postulantes hoy.',
                    textoAccion: 'Publicar vacante',
                    alPresionar: () => _publicar(context),
                  )
                else
                  for (final v in abiertas) ...[
                    _TarjetaMiVacante(vacante: v),
                    const SizedBox(height: JfrMedidas.e12),
                  ],
                if (cerradas.isNotEmpty) ...[
                  const SizedBox(height: JfrMedidas.e12),
                  Text('Cerradas', style: textos.titleLarge),
                  const SizedBox(height: JfrMedidas.e12),
                  for (final v in cerradas) ...[
                    _TarjetaMiVacante(vacante: v),
                    const SizedBox(height: JfrMedidas.e12),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AvisoRevision extends StatelessWidget {
  const _AvisoRevision();

  @override
  Widget build(BuildContext context) {
    final estilo = context.jfr;
    final textos = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        JfrMedidas.e16,
        JfrMedidas.e12,
        JfrMedidas.e8,
        JfrMedidas.e12,
      ),
      decoration: BoxDecoration(
        color: estilo.pendienteFondo,
        borderRadius: BorderRadius.circular(JfrMedidas.radioTarjeta),
      ),
      child: Row(
        children: [
          Icon(Icons.hourglass_top_rounded, color: estilo.pendiente),
          const SizedBox(width: JfrMedidas.e12),
          Expanded(
            child: Text(
              'Tu cuenta está en revisión. Podrás publicar en cuanto la '
              'aprobemos.',
              style: textos.bodyMedium?.copyWith(color: estilo.pendiente),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: estilo.pendiente),
            onPressed: () => context.push(Rutas.eRevision),
            child: const Text('Ver'),
          ),
        ],
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  const _Resumen({required this.valor, required this.etiqueta});

  final String valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: JfrMedidas.e12,
            horizontal: JfrMedidas.e8,
          ),
          child: Column(
            children: [
              Text(
                valor,
                style: context.jfr.cifra.copyWith(color: JfrColores.medianoche),
              ),
              Text(etiqueta, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaMiVacante extends StatelessWidget {
  const _TarjetaMiVacante({required this.vacante});

  final Vacante vacante;

  Future<void> _cambiarEstado(BuildContext context) async {
    final almacen = Almacen.instancia;
    final abierta = vacante.estado == EstadoVacante.abierta;

    if (abierta) {
      final confirmado = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.lock_outline_rounded),
          title: const Text('¿Cerrar esta vacante?'),
          content: Text(
            '"${vacante.titulo}" dejará de aparecer a los trabajadores. '
            'Podrás reabrirla después.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Dejar abierta'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Cerrar vacante'),
            ),
          ],
        ),
      );
      if (confirmado != true) return;
    }

    almacen.cambiarEstadoVacante(
      vacante,
      abierta ? EstadoVacante.cerrada : EstadoVacante.abierta,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(abierta ? 'Vacante cerrada.' : 'Vacante reabierta.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final abierta = vacante.estado == EstadoVacante.abierta;
    final total = Almacen.instancia.postulantesDe(vacante.id).length;

    return TarjetaBoleta(
      vacante: vacante,
      alTocar: () => StatefulNavigationShell.of(context).goBranch(1),
      insignia: abierta
          ? const InsigniaEstado(tipo: TipoEstado.exito, texto: 'Abierta')
          : const InsigniaEstado(tipo: TipoEstado.neutro, texto: 'Cerrada'),
      pie: Row(
        children: [
          Expanded(
            child: TextButton.icon(
              style: TextButton.styleFrom(alignment: Alignment.centerLeft),
              onPressed: () => StatefulNavigationShell.of(context).goBranch(1),
              icon: const Icon(Icons.people_outline_rounded),
              label: Text(total == 1 ? '1 postulante' : '$total postulantes'),
            ),
          ),
          TextButton(
            onPressed: () => _cambiarEstado(context),
            child: Text(abierta ? 'Cerrar' : 'Reabrir'),
          ),
        ],
      ),
    );
  }
}
