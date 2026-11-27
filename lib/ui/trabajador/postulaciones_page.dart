import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/modelos.dart';

/// Mis postulaciones, con una pestaña por estado.
class PostulacionesPage extends StatelessWidget {
  const PostulacionesPage({super.key});

  static const _pestanas = [
    (EstadoPostulacion.pendiente, 'Pendientes'),
    (EstadoPostulacion.aceptada, 'Aceptadas'),
    (EstadoPostulacion.rechazada, 'Rechazadas'),
    (EstadoPostulacion.retirada, 'Retiradas'),
  ];

  @override
  Widget build(BuildContext context) {
    final almacen = Almacen.instancia;

    return DefaultTabController(
      length: _pestanas.length,
      child: ListenableBuilder(
        listenable: almacen,
        builder: (context, _) => Scaffold(
          appBar: BarraJfr(
            titulo: 'Mis postulaciones',
            inferior: TabBar(
              isScrollable: true,
              tabs: [
                for (final (estado, nombre) in _pestanas)
                  Tab(
                    text:
                        '$nombre (${almacen.postulacionesCon(estado).length})',
                  ),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              for (final (estado, _) in _pestanas)
                _ListaPostulaciones(
                  postulaciones: almacen.postulacionesCon(estado),
                  estado: estado,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListaPostulaciones extends StatelessWidget {
  const _ListaPostulaciones({
    required this.postulaciones,
    required this.estado,
  });

  final List<Postulacion> postulaciones;
  final EstadoPostulacion estado;

  Future<void> _actualizar(BuildContext context) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Tus postulaciones están al día.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => _actualizar(context),
      child: postulaciones.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [_vacio(context)],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(JfrMedidas.e16),
              itemCount: postulaciones.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: JfrMedidas.e12),
              itemBuilder: (context, i) =>
                  _TarjetaPostulacion(postulacion: postulaciones[i]),
            ),
    );
  }

  Widget _vacio(BuildContext context) {
    void irAInicio() => StatefulNavigationShell.of(context).goBranch(0);

    return switch (estado) {
      EstadoPostulacion.pendiente => EstadoVacio(
        icono: Icons.hourglass_empty_rounded,
        titulo: 'No tienes postulaciones pendientes',
        mensaje: 'Busca una vacante cerca de ti y postúlate en un minuto.',
        textoAccion: 'Buscar vacantes',
        alPresionar: irAInicio,
      ),
      EstadoPostulacion.aceptada => EstadoVacio(
        icono: Icons.handshake_outlined,
        titulo: 'Aún no te han aceptado',
        mensaje: 'Cuando un empleador te acepte, aparecerá aquí su contacto.',
        textoAccion: 'Buscar vacantes',
        alPresionar: irAInicio,
      ),
      EstadoPostulacion.rechazada => const EstadoVacio(
        icono: Icons.sentiment_satisfied_outlined,
        titulo: 'Sin postulaciones rechazadas',
        mensaje: 'Aquí verás las vacantes en las que eligieron a alguien más.',
      ),
      EstadoPostulacion.retirada => const EstadoVacio(
        icono: Icons.inventory_2_outlined,
        titulo: 'Sin postulaciones retiradas',
        mensaje: 'Si retiras una postulación pendiente, la verás aquí.',
      ),
    };
  }
}

class _TarjetaPostulacion extends StatelessWidget {
  const _TarjetaPostulacion({required this.postulacion});

  final Postulacion postulacion;

  Vacante get _vacante => postulacion.vacante;

  void _demo(BuildContext context, String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _retirar(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.undo_rounded, color: JfrColores.error),
        title: const Text('¿Retirar tu postulación?'),
        content: Text(
          'El empleador ya no verá tu postulación a "${_vacante.titulo}". '
          'Podrás volver a postularte mientras la vacante siga abierta.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Conservar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: JfrColores.error,
              foregroundColor: JfrColores.blanco,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Retirar postulación'),
          ),
        ],
      ),
    );
    if (confirmado != true || !context.mounted) return;

    final almacen = Almacen.instancia;
    final original = postulacion;
    almacen.retirar(original);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Retiraste tu postulación.'),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () => almacen.restaurar(original),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final estado = postulacion.estado;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Rutas.tVacante(_vacante.id)),
        child: Padding(
          padding: const EdgeInsets.all(JfrMedidas.e16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(_vacante.titulo, style: textos.titleMedium),
                  ),
                  const SizedBox(width: JfrMedidas.e8),
                  InsigniaEstado.postulacion(estado),
                ],
              ),
              const SizedBox(height: JfrMedidas.e4),
              Text(
                _vacante.empleador,
                style: textos.bodyMedium?.copyWith(color: JfrColores.indigo),
              ),
              const SizedBox(height: JfrMedidas.e12),
              Row(
                children: [
                  const Icon(
                    Icons.event_outlined,
                    size: 16,
                    color: JfrColores.indigo,
                  ),
                  const SizedBox(width: JfrMedidas.e4),
                  Expanded(
                    child: Text(
                      '${_vacante.fecha} · ${_vacante.horario}',
                      style: textos.bodySmall,
                    ),
                  ),
                  PildoraPago(
                    pago: _vacante.pago,
                    periodo: _vacante.periodoPago,
                  ),
                ],
              ),
              const SizedBox(height: JfrMedidas.e8),
              Text(
                'Te postulaste: ${postulacion.fecha}',
                style: textos.bodySmall,
              ),
              ..._acciones(context, estado, textos),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _acciones(
    BuildContext context,
    EstadoPostulacion estado,
    TextTheme textos,
  ) {
    switch (estado) {
      case EstadoPostulacion.aceptada:
        return [
          const SizedBox(height: JfrMedidas.e12),
          Container(
            padding: const EdgeInsets.all(JfrMedidas.e12),
            decoration: BoxDecoration(
              color: context.jfr.exitoFondo,
              borderRadius: BorderRadius.circular(JfrMedidas.radioBoton),
            ),
            child: Text(
              '¡Te aceptaron! Preséntate el ${_vacante.fecha} a las '
              '${_vacante.horario.split(' ').first}.',
              style: textos.bodyMedium?.copyWith(color: context.jfr.exito),
            ),
          ),
          const SizedBox(height: JfrMedidas.e12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _demo(
                    context,
                    'Llamando a ${_vacante.empleador}… (demo)',
                  ),
                  icon: const Icon(Icons.call_outlined),
                  label: const Text('Llamar'),
                ),
              ),
              const SizedBox(width: JfrMedidas.e12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: context.jfr.exito,
                    foregroundColor: JfrColores.blanco,
                  ),
                  onPressed: () => _demo(context, 'Abriendo WhatsApp… (demo)'),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('WhatsApp'),
                ),
              ),
            ],
          ),
        ];
      case EstadoPostulacion.pendiente:
        return [
          const SizedBox(height: JfrMedidas.e8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: JfrColores.error),
              onPressed: () => _retirar(context),
              icon: const Icon(Icons.undo_rounded),
              label: const Text('Retirar postulación'),
            ),
          ),
        ];
      case EstadoPostulacion.rechazada:
        return [
          const SizedBox(height: JfrMedidas.e8),
          Text(
            'El empleador eligió a otra persona. ¡Sigue intentando!',
            style: textos.bodySmall,
          ),
        ];
      case EstadoPostulacion.retirada:
        return const [];
    }
  }
}
