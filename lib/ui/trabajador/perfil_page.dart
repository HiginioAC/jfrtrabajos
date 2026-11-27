import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/mock.dart';
import '../../servicios/camara.dart';
import '../../servicios/seguridad.dart';
import '../comunes/cerrar_sesion.dart';
import '../comunes/datos_locales_page.dart';
import '../comunes/validadores.dart';

/// Mi perfil y cuenta del trabajador.
class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  static const _dias = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
  static const _oficios = ['Albañilería', 'Pintura', 'Mudanzas'];

  void _demo(BuildContext context, String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final almacen = Almacen.instancia;
    final textos = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: almacen,
      builder: (context, _) => Scaffold(
        appBar: BarraJfr(
          titulo: 'Mi perfil',
          acciones: [
            IconButton(
              tooltip: 'Editar mis datos',
              onPressed: () => _editarPerfil(context),
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            JfrMedidas.e16,
            JfrMedidas.e8,
            JfrMedidas.e16,
            JfrMedidas.e32,
          ),
          children: [
            _Encabezado(almacen: almacen),
            const SizedBox(height: JfrMedidas.e24),
            Text('Mis oficios', style: textos.titleLarge),
            const SizedBox(height: JfrMedidas.e8),
            Wrap(
              spacing: JfrMedidas.e8,
              runSpacing: JfrMedidas.e8,
              children: [for (final o in _oficios) ChipCategoria(texto: o)],
            ),
            const SizedBox(height: JfrMedidas.e24),
            Text('Días que puedo trabajar', style: textos.titleLarge),
            const SizedBox(height: JfrMedidas.e8),
            Wrap(
              spacing: JfrMedidas.e8,
              children: [
                for (var i = 0; i < _dias.length; i++)
                  FilterChip(
                    label: Text(_dias[i]),
                    selected: almacen.disponibilidad.contains(i),
                    onSelected: (_) => almacen.cambiarDisponibilidad(i),
                  ),
              ],
            ),
            const SizedBox(height: JfrMedidas.e24),
            Text('Cuenta', style: textos.titleLarge),
            const SizedBox(height: JfrMedidas.e8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.phone_outlined),
                    title: const Text('Celular'),
                    subtitle: Text(almacen.celular),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _editarPerfil(context),
                  ),
                  const Divider(indent: 56),
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('Avisos al celular'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(Rutas.tAvisosCelular),
                  ),
                  const Divider(indent: 56),
                  const _InterruptorHuella(),
                  const Divider(indent: 56),
                  ListTile(
                    leading: const Icon(Icons.storage_rounded),
                    title: const Text('Datos guardados en el teléfono'),
                    subtitle: const Text(
                      'Base de datos SQLite y sesión cifrada',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const DatosLocalesPage(),
                          ),
                        ),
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

  void _editarPerfil(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const _EditarPerfilHoja(),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.almacen});

  final Almacen almacen;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final iniciales = almacen.nombre
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0])
        .join();
    final postulaciones = almacen.postulaciones
        .where((p) => p.estado != EstadoPostulacion.retirada)
        .length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(JfrMedidas.e16),
        child: Column(
          children: [
            Row(
              children: [
                _Avatar(iniciales: iniciales, foto: almacen.fotoPerfil),
                const SizedBox(width: JfrMedidas.e16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(almacen.nombre, style: textos.titleLarge),
                      const SizedBox(height: 2),
                      Text(almacen.oficio, style: textos.bodyMedium),
                      const SizedBox(height: JfrMedidas.e4),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 16,
                            color: JfrColores.indigo,
                          ),
                          const SizedBox(width: JfrMedidas.e4),
                          Flexible(
                            child: Text(almacen.zona, style: textos.bodySmall),
                          ),
                          const SizedBox(width: JfrMedidas.e8),
                          const SelloRevisado(),
                        ],
                      ),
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
                  valor: '${Mock.trabajador.trabajos}',
                  etiqueta: 'Trabajos',
                ),
                _Cifra(
                  valor: '${Mock.trabajador.calificacion}',
                  etiqueta: 'Calificación',
                  icono: Icons.star_rounded,
                ),
                _Cifra(valor: '$postulaciones', etiqueta: 'Postulaciones'),
              ],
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

class _EditarPerfilHoja extends StatefulWidget {
  const _EditarPerfilHoja();

  @override
  State<_EditarPerfilHoja> createState() => _EditarPerfilHojaState();
}

class _EditarPerfilHojaState extends State<_EditarPerfilHoja> {
  final _formulario = GlobalKey<FormState>();
  final _almacen = Almacen.instancia;
  late final _nombre = TextEditingController(text: _almacen.nombre);
  late final _oficio = TextEditingController(text: _almacen.oficio);
  late final _zona = TextEditingController(text: _almacen.zona);
  late final _celular = TextEditingController(
    text: _almacen.celular.replaceAll(' ', ''),
  );

  @override
  void dispose() {
    _nombre.dispose();
    _oficio.dispose();
    _zona.dispose();
    _celular.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!(_formulario.currentState?.validate() ?? false)) return;
    _almacen.actualizarPerfil(
      nombre: _nombre.text,
      oficio: _oficio.text,
      zona: _zona.text,
      celular: _celular.text,
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Guardamos tus datos.')));
  }

  @override
  Widget build(BuildContext context) {
    const espacio = SizedBox(height: JfrMedidas.e16);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          JfrMedidas.e24,
          0,
          JfrMedidas.e24,
          JfrMedidas.e24,
        ),
        child: Form(
          key: _formulario,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Editar mis datos',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: JfrMedidas.e16),
              CampoTexto(
                etiqueta: 'Nombre completo',
                controlador: _nombre,
                icono: Icons.person_outline_rounded,
                validador: Validar.nombre,
              ),
              espacio,
              CampoTexto(
                etiqueta: 'Oficio principal',
                controlador: _oficio,
                icono: Icons.handyman_outlined,
                validador: Validar.requerido('tu oficio principal'),
              ),
              espacio,
              CampoTexto(
                etiqueta: 'Zona donde vives',
                controlador: _zona,
                icono: Icons.place_outlined,
                validador: Validar.requerido('tu zona'),
              ),
              espacio,
              CampoTexto(
                etiqueta: 'Celular',
                pista: '10 dígitos',
                controlador: _celular,
                icono: Icons.phone_outlined,
                tipoTeclado: TextInputType.phone,
                accionTeclado: TextInputAction.done,
                formateadores: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validador: Validar.celular,
              ),
              const SizedBox(height: JfrMedidas.e24),
              BotonSello(texto: 'Guardar cambios', alPresionar: _guardar),
            ],
          ),
        ),
      ),
    );
  }
}

/// Foto de perfil: se toma con la cámara o se elige de la galería.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.iniciales, required this.foto});

  final String iniciales;
  final String? foto;

  Future<void> _cambiarFoto(BuildContext context) async {
    final opcion = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                JfrMedidas.e24,
                0,
                JfrMedidas.e24,
                JfrMedidas.e8,
              ),
              child: Text(
                'Foto de perfil',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tomar foto con la cámara'),
              onTap: () => Navigator.pop(context, 'camara'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(context, 'galeria'),
            ),
            if (foto != null)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: JfrColores.error,
                ),
                title: const Text('Quitar foto'),
                onTap: () => Navigator.pop(context, 'quitar'),
              ),
            const SizedBox(height: JfrMedidas.e8),
          ],
        ),
      ),
    );
    if (opcion == null || !context.mounted) return;
    final mensajero = ScaffoldMessenger.of(context);
    if (opcion == 'quitar') {
      Almacen.instancia.cambiarFoto(null);
      return;
    }
    try {
      final ruta = await Camara.obtenerFoto(desdeGaleria: opcion == 'galeria');
      if (ruta == null) return;
      Almacen.instancia.cambiarFoto(ruta);
      mensajero
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Actualizamos tu foto de perfil.')),
        );
    } on PlatformException catch (e) {
      mensajero
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              e.code == 'camera_access_denied'
                  ? 'Sin permiso de cámara. Actívalo en Ajustes para tomar tu foto.'
                  : 'No pudimos abrir la cámara.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final sinFoto = ColoredBox(
      color: JfrColores.medianoche,
      child: Center(
        child: Text(
          iniciales,
          style: textos.headlineMedium?.copyWith(color: JfrColores.oro),
        ),
      ),
    );

    return Semantics(
      button: true,
      label: 'Cambiar foto de perfil',
      child: GestureDetector(
        onTap: () => _cambiarFoto(context),
        child: SizedBox.square(
          dimension: 80,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(JfrMedidas.radioFoto),
                  child: foto == null
                      ? sinFoto
                      : Image.file(
                          File(foto!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => sinFoto,
                        ),
                ),
              ),
              Positioned(
                right: -6,
                bottom: -6,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: JfrColores.oro,
                    shape: BoxShape.circle,
                    border: Border.all(color: JfrColores.medianoche, width: 2),
                  ),
                  child: const Icon(
                    Icons.photo_camera_rounded,
                    size: 16,
                    color: JfrColores.medianoche,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Activa o desactiva el acceso con huella (sesión cifrada).
class _InterruptorHuella extends StatelessWidget {
  const _InterruptorHuella();

  Future<void> _cambiar(BuildContext context, bool activar) async {
    final almacen = Almacen.instancia;
    final mensajero = ScaffoldMessenger.of(context);
    void avisar(String texto) => mensajero
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));

    if (!activar) {
      almacen.cambiarPreferencia('huella', false);
      await Seguridad.borrarSesion();
      avisar('Borramos la sesión guardada. Entrarás con tu contraseña.');
      return;
    }
    if (!await Seguridad.huellaDisponible()) {
      avisar('Este celular no tiene una huella registrada.');
      return;
    }
    final resultado = await Seguridad.pedirHuella(
      'Confirma tu huella para activar el acceso rápido',
    );
    if (resultado != ResultadoHuella.aceptada) return;
    almacen.cambiarPreferencia('huella', true);
    await Seguridad.guardarSesion(almacen.rol);
    avisar('Listo: la próxima vez podrás entrar con tu huella.');
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: const Icon(Icons.fingerprint_rounded),
      title: const Text('Entrar con huella'),
      subtitle: const Text('Tu sesión se guarda cifrada en el celular'),
      value: Almacen.instancia.preferencia('huella'),
      onChanged: (valor) => _cambiar(context, valor),
    );
  }
}
