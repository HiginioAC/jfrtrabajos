import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/modelos.dart';

/// Crear cuenta, paso 1: elegir rol.
class RegistroRolPage extends StatefulWidget {
  const RegistroRolPage({super.key});

  @override
  State<RegistroRolPage> createState() => _RegistroRolPageState();
}

class _RegistroRolPageState extends State<RegistroRolPage> {
  Rol? _rol;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const BarraJfr(titulo: 'Crear cuenta', mostrarLogo: false),
      body: ListView(
        padding: const EdgeInsets.all(JfrMedidas.e24),
        children: [
          const IndicadorPaso(paso: 1, de: 2),
          const SizedBox(height: JfrMedidas.e24),
          Text('¿Cómo usarás JFRTrabajos?', style: textos.headlineMedium),
          const SizedBox(height: JfrMedidas.e8),
          Text(
            'Elige una opción. Podrás crear otra cuenta después.',
            style: textos.bodyLarge,
          ),
          const SizedBox(height: JfrMedidas.e24),
          _TarjetaRol(
            icono: Icons.handyman_outlined,
            titulo: 'Busco trabajo',
            descripcion:
                'Postúlate a trabajos por día cerca de tu casa y '
                'recibe invitaciones de empleadores.',
            seleccionada: _rol == Rol.trabajador,
            alTocar: () => setState(() => _rol = Rol.trabajador),
          ),
          const SizedBox(height: JfrMedidas.e16),
          _TarjetaRol(
            icono: Icons.storefront_outlined,
            titulo: 'Quiero contratar',
            descripcion:
                'Publica vacantes, revisa postulantes y elige a quién '
                'contratar.',
            seleccionada: _rol == Rol.empleador,
            alTocar: () => setState(() => _rol = Rol.empleador),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          JfrMedidas.e24,
          JfrMedidas.e8,
          JfrMedidas.e24,
          JfrMedidas.e16,
        ),
        child: BotonSello(
          texto: 'Continuar',
          icono: Icons.arrow_forward_rounded,
          alPresionar: _rol == null
              ? null
              : () => context.push('${Rutas.registroDatos}?rol=${_rol!.name}'),
        ),
      ),
    );
  }
}

/// "Paso 1 de 2" con barra de progreso.
class IndicadorPaso extends StatelessWidget {
  const IndicadorPaso({super.key, required this.paso, required this.de});

  final int paso;
  final int de;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Paso $paso de $de',
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: JfrMedidas.e8),
        ClipRRect(
          borderRadius: BorderRadius.circular(JfrMedidas.radioPildora),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: (paso - 1) / de, end: paso / de),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (context, valor, _) => LinearProgressIndicator(
              value: valor,
              minHeight: 6,
              color: JfrColores.medianoche,
              backgroundColor: JfrColores.lineaSuave,
              semanticsLabel: 'Paso $paso de $de',
            ),
          ),
        ),
      ],
    );
  }
}

class _TarjetaRol extends StatelessWidget {
  const _TarjetaRol({
    required this.icono,
    required this.titulo,
    required this.descripcion,
    required this.seleccionada,
    required this.alTocar,
  });

  final IconData icono;
  final String titulo;
  final String descripcion;
  final bool seleccionada;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    const radio = BorderRadius.all(Radius.circular(JfrMedidas.radioTarjeta));

    return Semantics(
      selected: seleccionada,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: seleccionada ? JfrColores.oroSuave : JfrColores.blanco,
          borderRadius: radio,
          border: Border.all(
            color: seleccionada ? JfrColores.medianoche : JfrColores.lineaSuave,
            width: seleccionada ? 2 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: alTocar,
            borderRadius: radio,
            child: Padding(
              padding: const EdgeInsets.all(JfrMedidas.e16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: seleccionada
                          ? JfrColores.medianoche
                          : JfrColores.indigoSuave,
                      borderRadius: BorderRadius.circular(JfrMedidas.radioFoto),
                    ),
                    child: Icon(
                      icono,
                      color: seleccionada
                          ? JfrColores.oro
                          : JfrColores.medianoche,
                    ),
                  ),
                  const SizedBox(width: JfrMedidas.e16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(titulo, style: textos.titleMedium),
                        const SizedBox(height: JfrMedidas.e4),
                        Text(descripcion, style: textos.bodyMedium),
                      ],
                    ),
                  ),
                  const SizedBox(width: JfrMedidas.e8),
                  Icon(
                    seleccionada
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: seleccionada
                        ? JfrColores.medianoche
                        : JfrColores.pizarra,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
