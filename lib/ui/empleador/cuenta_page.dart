import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/mock.dart';
import '../comunes/boton_avisos.dart';
import '../comunes/cerrar_sesion.dart';

/// Mi cuenta del empleador.
class CuentaPage extends StatelessWidget {
  const CuentaPage({super.key});

  void _demo(BuildContext context, String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final almacen = Almacen.instancia;
    final textos = Theme.of(context).textTheme;
    const empleador = Mock.empleador;

    return ListenableBuilder(
      listenable: almacen,
      builder: (context, _) => Scaffold(
        appBar: const BarraJfr(titulo: 'Mi cuenta', acciones: [BotonAvisos()]),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            JfrMedidas.e16,
            JfrMedidas.e8,
            JfrMedidas.e16,
            JfrMedidas.e32,
          ),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(JfrMedidas.e16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: JfrColores.medianoche,
                            borderRadius: BorderRadius.circular(
                              JfrMedidas.radioFoto,
                            ),
                          ),
                          child: const Icon(
                            Icons.storefront_rounded,
                            size: 36,
                            color: JfrColores.oro,
                          ),
                        ),
                        const SizedBox(width: JfrMedidas.e16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(empleador.nombre, style: textos.titleLarge),
                              const SizedBox(height: 2),
                              Text(
                                'Contacto: ${empleador.contacto}',
                                style: textos.bodyMedium,
                              ),
                              const SizedBox(height: JfrMedidas.e8),
                              if (almacen.cuentaEnRevision)
                                const InsigniaEstado(
                                  tipo: TipoEstado.pendiente,
                                  texto: 'En revisión',
                                )
                              else
                                const SelloRevisado(),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: JfrMedidas.e16),
                    const Divider(),
                    const SizedBox(height: JfrMedidas.e12),
                    Row(
                      children: [
                        _Cifra(
                          valor: '${almacen.misVacantes.length}',
                          etiqueta: 'Vacantes',
                        ),
                        _Cifra(
                          valor: '${almacen.contrataciones}',
                          etiqueta: 'Contrataciones',
                        ),
                        const _Cifra(
                          valor: '4.8',
                          etiqueta: 'Calificación',
                          icono: Icons.star_rounded,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: JfrMedidas.e24),
            Text('Datos del negocio', style: textos.titleLarge),
            const SizedBox(height: JfrMedidas.e8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.phone_outlined),
                    title: const Text('Celular'),
                    subtitle: Text(empleador.telefono),
                  ),
                  const Divider(indent: 56),
                  ListTile(
                    leading: const Icon(Icons.mail_outline_rounded),
                    title: const Text('Correo'),
                    subtitle: Text(empleador.correo),
                  ),
                  const Divider(indent: 56),
                  ListTile(
                    leading: const Icon(Icons.place_outlined),
                    title: const Text('Zona'),
                    subtitle: Text(empleador.zona),
                  ),
                ],
              ),
            ),
            const SizedBox(height: JfrMedidas.e24),
            Text('Configuración', style: textos.titleLarge),
            const SizedBox(height: JfrMedidas.e8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  if (almacen.cuentaEnRevision) ...[
                    ListTile(
                      leading: const Icon(Icons.hourglass_top_rounded),
                      title: const Text('Estado de la revisión'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(Rutas.eRevision),
                    ),
                    const Divider(indent: 56),
                  ],
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('Avisos al celular'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(Rutas.eAvisosCelular),
                  ),
                  const Divider(indent: 56),
                  ListTile(
                    leading: const Icon(Icons.help_outline_rounded),
                    title: const Text('Ayuda y soporte'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        _demo(context, 'Ayuda: soporte@jfrtrabajos.mx'),
                  ),
                  const Divider(indent: 56),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Términos y privacidad'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        _demo(context, 'No disponible en el prototipo.'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: JfrMedidas.e16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: JfrColores.error,
                side: const BorderSide(color: JfrColores.error, width: 1.5),
              ),
              onPressed: () => confirmarCerrarSesion(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Cerrar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cifra extends StatelessWidget {
  const _Cifra({required this.valor, required this.etiqueta, this.icono});

  final String valor;
  final String etiqueta;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icono != null) ...[
                Icon(icono, size: 18, color: JfrColores.medianoche),
                const SizedBox(width: 2),
              ],
              Text(
                valor,
                style: context.jfr.cifra.copyWith(color: JfrColores.medianoche),
              ),
            ],
          ),
          Text(etiqueta, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
