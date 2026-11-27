import 'package:flutter/material.dart';

import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/modelos.dart';

/// Preferencias de notificaciones push (interruptores).
class AvisosCelularPage extends StatelessWidget {
  const AvisosCelularPage({super.key});

  @override
  Widget build(BuildContext context) {
    final almacen = Almacen.instancia;
    final textos = Theme.of(context).textTheme;

    final que = almacen.rol == Rol.trabajador
        ? const [
            _Opcion(
              'vacantes',
              Icons.work_outline_rounded,
              'Nuevas vacantes cerca de ti',
              'Según tu zona y tu oficio.',
            ),
            _Opcion(
              'invitaciones',
              Icons.mail_outline_rounded,
              'Invitaciones de empleadores',
              'Cuando un empleador te invita a postularte.',
            ),
            _Opcion(
              'postulaciones',
              Icons.assignment_outlined,
              'Cambios en mis postulaciones',
              'Si te aceptan o te rechazan.',
            ),
            _Opcion(
              'recordatorios',
              Icons.alarm_rounded,
              'Recordatorio del día de trabajo',
              'Un aviso la noche anterior.',
            ),
          ]
        : const [
            _Opcion(
              'postulantes',
              Icons.person_add_alt,
              'Nuevos postulantes',
              'Cada vez que alguien se postula a tus vacantes.',
            ),
            _Opcion(
              'trabajos',
              Icons.construction_outlined,
              'Trabajos por finalizar',
              'Para que reseñes a quien contrataste.',
            ),
            _Opcion(
              'recordatorios',
              Icons.alarm_rounded,
              'Vacantes por vencer',
              'Un día antes de la fecha de la vacante.',
            ),
          ];

    const como = [
      _Opcion('sonido', Icons.volume_up_outlined, 'Sonido', null),
      _Opcion('vibracion', Icons.vibration_rounded, 'Vibración', null),
      _Opcion(
        'silencio',
        Icons.bedtime_outlined,
        'No molestar de noche',
        'Sin avisos de 22:00 a 7:00.',
      ),
    ];

    return Scaffold(
      appBar: const BarraJfr(titulo: 'Avisos al celular', mostrarLogo: false),
      body: ListenableBuilder(
        listenable: almacen,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(JfrMedidas.e16),
          children: [
            Text(
              'Elige qué avisos quieres recibir en tu celular. Siempre podrás '
              'verlos en la pestaña Avisos.',
              style: textos.bodyLarge,
            ),
            const SizedBox(height: JfrMedidas.e24),
            Text('Qué te avisamos', style: textos.titleLarge),
            const SizedBox(height: JfrMedidas.e8),
            _Grupo(opciones: que),
            const SizedBox(height: JfrMedidas.e24),
            Text('Cómo te avisamos', style: textos.titleLarge),
            const SizedBox(height: JfrMedidas.e8),
            const _Grupo(opciones: como),
          ],
        ),
      ),
    );
  }
}

class _Opcion {
  const _Opcion(this.clave, this.icono, this.titulo, this.detalle);

  final String clave;
  final IconData icono;
  final String titulo;
  final String? detalle;
}

class _Grupo extends StatelessWidget {
  const _Grupo({required this.opciones});

  final List<_Opcion> opciones;

  @override
  Widget build(BuildContext context) {
    final almacen = Almacen.instancia;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < opciones.length; i++) ...[
            if (i > 0) const Divider(indent: 56),
            SwitchListTile(
              secondary: Icon(opciones[i].icono),
              title: Text(opciones[i].titulo),
              subtitle: opciones[i].detalle == null
                  ? null
                  : Text(opciones[i].detalle!),
              value: almacen.preferencia(opciones[i].clave),
              onChanged: (v) =>
                  almacen.cambiarPreferencia(opciones[i].clave, v),
            ),
          ],
        ],
      ),
    );
  }
}
