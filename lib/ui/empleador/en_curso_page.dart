import 'package:flutter/material.dart';

import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/modelos.dart';
import '../comunes/boton_avisos.dart';
import 'finalizar_resenar_hoja.dart';

/// Trabajos en curso del empleador.
class EnCursoPage extends StatelessWidget {
  const EnCursoPage({super.key});

  Future<void> _actualizar(BuildContext context) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Todo al día.')));
  }

  @override
  Widget build(BuildContext context) {
    final almacen = Almacen.instancia;

    return Scaffold(
      appBar: const BarraJfr(
        titulo: 'Trabajos en curso',
        acciones: [BotonAvisos()],
      ),
      body: ListenableBuilder(
        listenable: almacen,
        builder: (context, _) => RefreshIndicator(
          onRefresh: () => _actualizar(context),
          child: almacen.trabajos.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    EstadoVacio(
                      icono: Icons.construction_outlined,
                      titulo: 'No tienes trabajos en curso',
                      mensaje:
                          'Cuando aceptes a alguien y empiece a trabajar, '
                          'lo verás aquí.',
                    ),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(JfrMedidas.e16),
                  itemCount: almacen.trabajos.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: JfrMedidas.e12),
                  itemBuilder: (context, i) =>
                      _TarjetaTrabajo(trabajo: almacen.trabajos[i]),
                ),
        ),
      ),
    );
  }
}

class _TarjetaTrabajo extends StatelessWidget {
  const _TarjetaTrabajo({required this.trabajo});

  final TrabajoEnCurso trabajo;

  Future<void> _finalizar(BuildContext context) async {
    final mensajero = ScaffoldMessenger.of(context);
    final listo = await mostrarFinalizarResenar(context, trabajo);
    if (listo != true) return;
    Almacen.instancia.finalizarTrabajo(trabajo);
    mensajero
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Trabajo finalizado. ¡Gracias por tu reseña!'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final porcentaje = (trabajo.progreso * 100).round();
    final iniciales = trabajo.trabajador
        .split(' ')
        .take(2)
        .map((p) => p[0])
        .join();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(JfrMedidas.e16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ChipCategoria(texto: trabajo.vacante.categoria),
                const Spacer(),
                const InsigniaEstado(
                  tipo: TipoEstado.pendiente,
                  texto: 'En curso',
                  icono: Icons.construction_rounded,
                ),
              ],
            ),
            const SizedBox(height: JfrMedidas.e8),
            Text(trabajo.vacante.titulo, style: textos.titleMedium),
            const SizedBox(height: JfrMedidas.e12),
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: JfrColores.medianoche,
                    borderRadius: BorderRadius.circular(JfrMedidas.radioFoto),
                  ),
                  child: Text(
                    iniciales,
                    style: textos.labelLarge?.copyWith(
                      color: JfrColores.oro,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: JfrMedidas.e12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trabajo.trabajador,
                        style: textos.bodyLarge?.copyWith(
                          color: JfrColores.medianoche,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${trabajo.inicio} · ${trabajo.vacante.zona}',
                        style: textos.bodySmall,
                      ),
                    ],
                  ),
                ),
                PildoraPago(
                  pago: trabajo.vacante.pago,
                  periodo: trabajo.vacante.periodoPago,
                ),
              ],
            ),
            const SizedBox(height: JfrMedidas.e16),
            Row(
              children: [
                Text('Avance estimado', style: textos.bodySmall),
                const Spacer(),
                Text(
                  '$porcentaje %',
                  style: textos.bodySmall?.copyWith(
                    color: JfrColores.medianoche,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: JfrMedidas.e4),
            ClipRRect(
              borderRadius: BorderRadius.circular(JfrMedidas.radioPildora),
              child: LinearProgressIndicator(
                value: trabajo.progreso,
                minHeight: 8,
                color: JfrColores.medianoche,
                backgroundColor: JfrColores.indigoSuave,
                semanticsLabel: 'Avance estimado',
                semanticsValue: '$porcentaje %',
              ),
            ),
            const SizedBox(height: JfrMedidas.e16),
            BotonSello(
              texto: 'Finalizar y reseñar',
              icono: Icons.rate_review_outlined,
              alPresionar: () => _finalizar(context),
            ),
          ],
        ),
      ),
    );
  }
}
