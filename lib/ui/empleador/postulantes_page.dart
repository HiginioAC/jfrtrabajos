import 'package:flutter/material.dart';

import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/modelos.dart';
import '../comunes/boton_avisos.dart';

/// Postulantes a las vacantes del empleador: Aceptar / Rechazar.
class PostulantesPage extends StatefulWidget {
  const PostulantesPage({super.key});

  @override
  State<PostulantesPage> createState() => _PostulantesPageState();
}

class _PostulantesPageState extends State<PostulantesPage> {
  /// `null` muestra los postulantes de todas las vacantes.
  String? _vacanteId;

  Future<void> _actualizar() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('No hay postulantes nuevos.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final almacen = Almacen.instancia;

    return ListenableBuilder(
      listenable: almacen,
      builder: (context, _) {
        final conPostulantes = almacen.misVacantes
            .where((v) => almacen.postulantesDe(v.id).isNotEmpty)
            .toList();
        final lista =
            (_vacanteId == null
                    ? almacen.postulantes
                    : almacen.postulantesDe(_vacanteId!))
                .toList()
              // Los pendientes primero.
              ..sort(
                (a, b) => (a.estado == EstadoPostulacion.pendiente ? 0 : 1)
                    .compareTo(b.estado == EstadoPostulacion.pendiente ? 0 : 1),
              );

        return Scaffold(
          appBar: BarraJfr(
            titulo: 'Postulantes',
            acciones: const [BotonAvisos()],
            inferior: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: SizedBox(
                height: 56,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: JfrMedidas.e16,
                  ),
                  children: [
                    ChoiceChip(
                      label: Text('Todas (${almacen.postulantes.length})'),
                      selected: _vacanteId == null,
                      onSelected: (_) => setState(() => _vacanteId = null),
                    ),
                    for (final v in conPostulantes) ...[
                      const SizedBox(width: JfrMedidas.e8),
                      ChoiceChip(
                        label: Text(
                          '${v.titulo} (${almacen.postulantesDe(v.id).length})',
                        ),
                        selected: _vacanteId == v.id,
                        onSelected: (_) => setState(() => _vacanteId = v.id),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          body: RefreshIndicator(
            onRefresh: _actualizar,
            child: lista.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      EstadoVacio(
                        icono: Icons.people_outline_rounded,
                        titulo: 'Aún no hay postulantes',
                        mensaje:
                            'Cuando alguien se postule a tus vacantes, '
                            'aparecerá aquí.',
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(JfrMedidas.e16),
                    itemCount: lista.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: JfrMedidas.e12),
                    itemBuilder: (context, i) =>
                        _TarjetaPostulante(postulante: lista[i]),
                  ),
          ),
        );
      },
    );
  }
}

class _TarjetaPostulante extends StatelessWidget {
  const _TarjetaPostulante({required this.postulante});

  final Postulante postulante;

  void _mostrar(BuildContext context, String texto, {SnackBarAction? accion}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto), action: accion));
  }

  void _aceptar(BuildContext context) {
    final almacen = Almacen.instancia;
    final original = postulante;
    almacen.decidir(original, EstadoPostulacion.aceptada);
    _mostrar(
      context,
      'Aceptaste a ${postulante.nombre}. Le avisamos para que se presente.',
      accion: SnackBarAction(
        label: 'Deshacer',
        onPressed: () => almacen.restaurarPostulante(original),
      ),
    );
  }

  Future<void> _rechazar(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.person_remove_outlined, color: JfrColores.error),
        title: Text('¿Rechazar a ${postulante.nombre}?'),
        content: const Text(
          'Le avisaremos que elegiste a otra persona. No verá el motivo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: JfrColores.error,
              foregroundColor: JfrColores.blanco,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Rechazar'),
          ),
        ],
      ),
    );
    if (confirmado != true || !context.mounted) return;

    final almacen = Almacen.instancia;
    final original = postulante;
    almacen.decidir(original, EstadoPostulacion.rechazada);
    _mostrar(
      context,
      'Rechazaste a ${postulante.nombre}.',
      accion: SnackBarAction(
        label: 'Deshacer',
        onPressed: () => almacen.restaurarPostulante(original),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final vacante = Almacen.instancia.miVacante(postulante.vacanteId);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(JfrMedidas.e16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: JfrColores.indigoSuave,
                    borderRadius: BorderRadius.circular(JfrMedidas.radioFoto),
                  ),
                  child: Text(postulante.iniciales, style: textos.titleMedium),
                ),
                const SizedBox(width: JfrMedidas.e12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(postulante.nombre, style: textos.titleMedium),
                      Text(postulante.oficio, style: textos.bodyMedium),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: JfrColores.medianoche,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${postulante.calificacion} · '
                            '${postulante.trabajosHechos} trabajos',
                            style: textos.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                InsigniaEstado.postulacion(postulante.estado),
              ],
            ),
            if (vacante != null) ...[
              const SizedBox(height: JfrMedidas.e12),
              Row(
                children: [
                  const Icon(
                    Icons.work_outline_rounded,
                    size: 16,
                    color: JfrColores.indigo,
                  ),
                  const SizedBox(width: JfrMedidas.e4),
                  Expanded(
                    child: Text(
                      'Para: ${vacante.titulo}',
                      style: textos.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            ..._acciones(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _acciones(BuildContext context) {
    switch (postulante.estado) {
      case EstadoPostulacion.pendiente:
        return [
          const SizedBox(height: JfrMedidas.e16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: JfrColores.error,
                    side: const BorderSide(color: JfrColores.error, width: 1.5),
                  ),
                  onPressed: () => _rechazar(context),
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Rechazar'),
                ),
              ),
              const SizedBox(width: JfrMedidas.e12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _aceptar(context),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Aceptar'),
                ),
              ),
            ],
          ),
        ];
      case EstadoPostulacion.aceptada:
        return [
          const SizedBox(height: JfrMedidas.e12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _mostrar(
                    context,
                    'Llamando a ${postulante.nombre}… (demo)',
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
                  onPressed: () =>
                      _mostrar(context, 'Abriendo WhatsApp… (demo)'),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('WhatsApp'),
                ),
              ),
            ],
          ),
        ];
      case EstadoPostulacion.rechazada:
      case EstadoPostulacion.retirada:
        return const [];
    }
  }
}
