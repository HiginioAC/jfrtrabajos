import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/mock.dart';

/// Lista de avisos (común a trabajador y empleador).
class AvisosPage extends StatelessWidget {
  const AvisosPage({super.key});

  Future<void> _actualizar(BuildContext context) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Estás al día.')));
  }

  @override
  Widget build(BuildContext context) {
    final almacen = Almacen.instancia;
    final esTrabajador = almacen.rol == Rol.trabajador;

    return ListenableBuilder(
      listenable: almacen,
      builder: (context, _) {
        final nuevos = almacen.avisos.where((a) => !almacen.estaLeido(a));
        final anteriores = almacen.avisos.where(almacen.estaLeido);

        return Scaffold(
          appBar: BarraJfr(
            titulo: 'Avisos',
            acciones: [
              IconButton(
                tooltip: 'Marcar todos como leídos',
                onPressed: nuevos.isEmpty ? null : almacen.marcarTodosLeidos,
                icon: const Icon(Icons.done_all_rounded),
              ),
              IconButton(
                tooltip: 'Avisos al celular',
                onPressed: () => context.push(
                  esTrabajador ? Rutas.tAvisosCelular : Rutas.eAvisosCelular,
                ),
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => _actualizar(context),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                JfrMedidas.e16,
                JfrMedidas.e8,
                JfrMedidas.e16,
                JfrMedidas.e24,
              ),
              children: [
                if (nuevos.isNotEmpty) ...[
                  const _Encabezado('Nuevos'),
                  for (final aviso in nuevos) _TarjetaAviso(aviso: aviso),
                ],
                if (anteriores.isNotEmpty) ...[
                  const _Encabezado('Anteriores'),
                  for (final aviso in anteriores) _TarjetaAviso(aviso: aviso),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        JfrMedidas.e4,
        JfrMedidas.e16,
        0,
        JfrMedidas.e8,
      ),
      child: Text(texto, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _TarjetaAviso extends StatelessWidget {
  const _TarjetaAviso({required this.aviso});

  final Aviso aviso;

  IconData get _icono {
    if (aviso.esInvitacion) return Icons.mail_outline_rounded;
    if (aviso.titulo.contains('aceptaron')) return Icons.check_circle_outline;
    if (aviso.titulo.contains('postulante')) return Icons.person_add_alt;
    if (aviso.titulo.contains('revisión')) return Icons.hourglass_top_rounded;
    return Icons.notifications_none_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final almacen = Almacen.instancia;
    final leido = almacen.estaLeido(aviso);
    final textos = Theme.of(context).textTheme;
    const radio = BorderRadius.all(Radius.circular(JfrMedidas.radioTarjeta));

    return Padding(
      padding: const EdgeInsets.only(bottom: JfrMedidas.e12),
      child: Semantics(
        label: leido ? null : 'Sin leer',
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: leido ? JfrColores.blanco : JfrColores.oroSuave,
            borderRadius: radio,
            border: Border.all(
              color: leido ? JfrColores.lineaSuave : JfrColores.oro,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radio,
              onTap: () => almacen.marcarLeido(aviso),
              child: Padding(
                padding: const EdgeInsets.all(JfrMedidas.e16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: leido
                            ? JfrColores.indigoSuave
                            : JfrColores.medianoche,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _icono,
                        size: 20,
                        color: leido ? JfrColores.medianoche : JfrColores.oro,
                      ),
                    ),
                    const SizedBox(width: JfrMedidas.e12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  aviso.titulo,
                                  style: textos.bodyLarge?.copyWith(
                                    color: JfrColores.medianoche,
                                    fontWeight: leido
                                        ? FontWeight.w500
                                        : FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (!leido)
                                Container(
                                  width: 10,
                                  height: 10,
                                  margin: const EdgeInsets.only(
                                    left: JfrMedidas.e8,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: JfrColores.medianoche,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: JfrMedidas.e4),
                          Text(aviso.mensaje, style: textos.bodyMedium),
                          const SizedBox(height: JfrMedidas.e8),
                          Text(aviso.hace, style: textos.bodySmall),
                          if (aviso.esInvitacion) ...[
                            const SizedBox(height: JfrMedidas.e12),
                            OutlinedButton.icon(
                              onPressed: () {
                                almacen.marcarLeido(aviso);
                                context.push(Rutas.tVacante('v4'));
                              },
                              icon: const Icon(Icons.visibility_outlined),
                              label: const Text('Ver vacante'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
