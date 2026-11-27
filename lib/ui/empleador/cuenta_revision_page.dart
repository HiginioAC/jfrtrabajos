import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';

/// Cuenta del empleador en revisión, después de registrarse.
class CuentaRevisionPage extends StatelessWidget {
  const CuentaRevisionPage({super.key});

  void _simularAprobacion(BuildContext context) {
    Almacen.instancia.aprobarCuenta();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('¡Cuenta aprobada! Ya puedes publicar vacantes.'),
        ),
      );
    context.go(Rutas.eVacantes);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final enRevision = Almacen.instancia.cuentaEnRevision;

    return Scaffold(
      appBar: const BarraJfr(titulo: 'Cuenta en revisión'),
      body: ListView(
        padding: const EdgeInsets.all(JfrMedidas.e24),
        children: [
          Center(
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: JfrColores.oroSuave,
                shape: BoxShape.circle,
                border: Border.all(color: JfrColores.oro, width: 2),
              ),
              child: const Icon(
                Icons.hourglass_top_rounded,
                size: 52,
                color: JfrColores.medianoche,
              ),
            ),
          ),
          const SizedBox(height: JfrMedidas.e24),
          Text(
            'Estamos revisando tu cuenta',
            style: textos.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: JfrMedidas.e8),
          Text(
            'Revisamos los datos de cada empleador para que los trabajadores '
            'confíen en sus vacantes. Tarda menos de 24 horas y te avisamos '
            'por SMS.',
            style: textos.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: JfrMedidas.e32),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: JfrMedidas.e8),
              child: Column(
                children: [
                  const _Paso(
                    tipo: TipoEstado.exito,
                    titulo: 'Cuenta creada',
                    detalle: 'Tus datos llegaron bien.',
                  ),
                  _Paso(
                    tipo: enRevision ? TipoEstado.pendiente : TipoEstado.exito,
                    titulo: 'Revisión de datos',
                    detalle: enRevision
                        ? 'En curso. Te avisaremos al terminar.'
                        : 'Aprobada.',
                  ),
                  _Paso(
                    tipo: enRevision ? TipoEstado.neutro : TipoEstado.exito,
                    titulo: 'Publicar tu primera vacante',
                    detalle: enRevision
                        ? 'Disponible al aprobar tu cuenta.'
                        : 'Ya puedes publicar.',
                    ultimo: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: JfrMedidas.e32),
          BotonSello(
            texto: 'Ir a mis vacantes',
            icono: Icons.arrow_forward_rounded,
            alPresionar: () => context.go(Rutas.eVacantes),
          ),
          if (enRevision) ...[
            const SizedBox(height: JfrMedidas.e8),
            TextButton(
              onPressed: () => _simularAprobacion(context),
              child: const Text('Simular aprobación (demo)'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Paso extends StatelessWidget {
  const _Paso({
    required this.tipo,
    required this.titulo,
    required this.detalle,
    this.ultimo = false,
  });

  final TipoEstado tipo;
  final String titulo;
  final String detalle;
  final bool ultimo;

  @override
  Widget build(BuildContext context) {
    final estilo = context.jfr;
    final textos = Theme.of(context).textTheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: JfrMedidas.e16),
          Column(
            children: [
              const SizedBox(height: JfrMedidas.e12),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: estilo.fondoDe(tipo),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  InsigniaEstado.iconoDe(tipo),
                  size: 20,
                  color: estilo.colorDe(tipo),
                ),
              ),
              if (!ultimo)
                const Expanded(
                  child: VerticalDivider(
                    width: 32,
                    thickness: 2,
                    color: JfrColores.lineaSuave,
                  ),
                ),
            ],
          ),
          const SizedBox(width: JfrMedidas.e12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: JfrMedidas.e12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: textos.bodyLarge?.copyWith(
                      color: JfrColores.medianoche,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(detalle, style: textos.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(width: JfrMedidas.e16),
        ],
      ),
    );
  }
}
