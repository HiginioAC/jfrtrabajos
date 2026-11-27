import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/mock.dart';
import '../../servicios/sonidos.dart';
import 'confirmar_postulacion_hoja.dart';

/// Detalle de una vacante con barra fija de pago y "Postularme".
class DetalleVacantePage extends StatelessWidget {
  const DetalleVacantePage({super.key, required this.vacanteId});

  final String vacanteId;

  Future<void> _postularme(BuildContext context, Vacante vacante) async {
    final router = GoRouter.of(context);
    final mensajero = ScaffoldMessenger.of(context);

    final enviada = await mostrarConfirmarPostulacion(context, vacante);
    if (enviada != true) return;

    Almacen.instancia.postularse(vacante);
    await Sonidos.postulacionEnviada();
    mensajero
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('¡Listo! Te postulaste a "${vacante.titulo}".'),
          action: SnackBarAction(
            label: 'Ver',
            onPressed: () => router.go(Rutas.tPostulaciones),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final vacante = Almacen.instancia.vacante(vacanteId);
    final textos = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Almacen.instancia,
      builder: (context, _) {
        final postulacion = Almacen.instancia.postulacionDe(vacante.id);

        return Scaffold(
          appBar: const BarraJfr(titulo: 'Vacante', mostrarLogo: false),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              JfrMedidas.e16,
              JfrMedidas.e8,
              JfrMedidas.e16,
              JfrMedidas.e32,
            ),
            children: [
              Row(
                children: [
                  ChipCategoria(texto: vacante.categoria),
                  const Spacer(),
                  if (postulacion != null)
                    InsigniaEstado.postulacion(postulacion.estado)
                  else if (vacante.estado == EstadoVacante.cerrada)
                    const InsigniaEstado(
                      tipo: TipoEstado.neutro,
                      texto: 'Cerrada',
                    ),
                ],
              ),
              const SizedBox(height: JfrMedidas.e12),
              Text(vacante.titulo, style: textos.headlineMedium),
              const SizedBox(height: JfrMedidas.e8),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      vacante.empleador,
                      style: textos.bodyLarge?.copyWith(
                        color: JfrColores.indigo,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (vacante.empleadorRevisado) ...[
                    const SizedBox(width: JfrMedidas.e8),
                    const SelloRevisado(),
                  ],
                ],
              ),
              const SizedBox(height: JfrMedidas.e16),
              _Datos(vacante: vacante),
              const SizedBox(height: JfrMedidas.e24),
              Text('Qué harás', style: textos.titleLarge),
              const SizedBox(height: JfrMedidas.e8),
              Text(vacante.descripcion, style: textos.bodyLarge),
              if (vacante.requisitos.isNotEmpty) ...[
                const SizedBox(height: JfrMedidas.e24),
                Text('Requisitos', style: textos.titleLarge),
                const SizedBox(height: JfrMedidas.e8),
                for (final r in vacante.requisitos)
                  Padding(
                    padding: const EdgeInsets.only(bottom: JfrMedidas.e8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.check_circle_outline_rounded,
                            size: 20,
                            color: JfrColores.medianoche,
                          ),
                        ),
                        const SizedBox(width: JfrMedidas.e8),
                        Expanded(child: Text(r, style: textos.bodyLarge)),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: JfrMedidas.e16),
              Text('Quién contrata', style: textos.titleLarge),
              const SizedBox(height: JfrMedidas.e8),
              _Empleador(vacante: vacante),
            ],
          ),
          bottomNavigationBar: _BarraPago(
            vacante: vacante,
            postulacion: postulacion,
            alPostularme: () => _postularme(context, vacante),
          ),
        );
      },
    );
  }
}

class _Datos extends StatelessWidget {
  const _Datos({required this.vacante});

  final Vacante vacante;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(JfrMedidas.e16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _Dato(
                    icono: Icons.event_outlined,
                    etiqueta: 'Fecha',
                    valor: vacante.fecha,
                  ),
                ),
                Expanded(
                  child: _Dato(
                    icono: Icons.schedule_rounded,
                    etiqueta: 'Horario',
                    valor: vacante.horario,
                  ),
                ),
              ],
            ),
            const SizedBox(height: JfrMedidas.e16),
            Row(
              children: [
                Expanded(
                  child: _Dato(
                    icono: Icons.place_outlined,
                    etiqueta: 'Zona',
                    valor: vacante.zona,
                  ),
                ),
                Expanded(
                  child: _Dato(
                    icono: Icons.group_outlined,
                    etiqueta: 'Puestos',
                    valor: '${vacante.puestos}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: JfrColores.indigoSuave,
            borderRadius: BorderRadius.circular(JfrMedidas.radioBoton),
          ),
          child: Icon(icono, size: 20, color: JfrColores.medianoche),
        ),
        const SizedBox(width: JfrMedidas.e12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(etiqueta, style: textos.bodySmall),
              Text(
                valor,
                style: textos.bodyMedium?.copyWith(
                  color: JfrColores.medianoche,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Empleador extends StatelessWidget {
  const _Empleador({required this.vacante});

  final Vacante vacante;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final iniciales = vacante.empleador
        .split(' ')
        .take(2)
        .map((p) => p[0])
        .join();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(JfrMedidas.e16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: JfrColores.medianoche,
                borderRadius: BorderRadius.circular(JfrMedidas.radioFoto),
              ),
              child: Text(
                iniciales,
                style: textos.titleMedium?.copyWith(color: JfrColores.oro),
              ),
            ),
            const SizedBox(width: JfrMedidas.e12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vacante.empleador, style: textos.titleMedium),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: JfrColores.medianoche,
                      ),
                      const SizedBox(width: 2),
                      Text('4.8 · 32 trabajos', style: textos.bodyMedium),
                    ],
                  ),
                  Text(
                    vacante.empleadorRevisado
                        ? 'Datos revisados por JFRTrabajos'
                        : 'Empleador nuevo, aún sin revisar',
                    style: textos.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarraPago extends StatelessWidget {
  const _BarraPago({
    required this.vacante,
    required this.postulacion,
    required this.alPostularme,
  });

  final Vacante vacante;
  final Postulacion? postulacion;
  final VoidCallback alPostularme;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final cifra = context.jfr.cifra;

    final Widget accion;
    if (postulacion != null) {
      accion = OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(JfrMedidas.altoBotonPrincipal),
        ),
        onPressed: () => context.go(Rutas.tPostulaciones),
        icon: const Icon(Icons.assignment_turned_in_outlined),
        label: const Text('Ver mi postulación'),
      );
    } else if (vacante.estado == EstadoVacante.cerrada) {
      accion = const BotonSello(texto: 'Vacante cerrada', alPresionar: null);
    } else {
      accion = BotonSello(
        texto: 'Postularme',
        icono: Icons.send_rounded,
        alPresionar: alPostularme,
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: JfrColores.blanco,
        border: Border(top: BorderSide(color: JfrColores.lineaSuave)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          JfrMedidas.e16,
          JfrMedidas.e12,
          JfrMedidas.e16,
          JfrMedidas.e12,
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pago', style: textos.bodySmall),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: formatearPago(vacante.pago)),
                      TextSpan(
                        text: ' /${vacante.periodoPago}',
                        style: textos.bodySmall,
                      ),
                    ],
                  ),
                  style: cifra.copyWith(color: JfrColores.medianoche),
                ),
              ],
            ),
            const SizedBox(width: JfrMedidas.e16),
            Expanded(child: accion),
          ],
        ),
      ),
    );
  }
}
