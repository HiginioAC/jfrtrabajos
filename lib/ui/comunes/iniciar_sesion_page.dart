import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/modelos.dart';
import '../../servicios/seguridad.dart';
import 'validadores.dart';

class IniciarSesionPage extends StatefulWidget {
  const IniciarSesionPage({super.key});

  @override
  State<IniciarSesionPage> createState() => _IniciarSesionPageState();
}

class _IniciarSesionPageState extends State<IniciarSesionPage> {
  final _formulario = GlobalKey<FormState>();
  var _verContrasena = false;

  /// Hay una sesión cifrada guardada y el celular tiene huella.
  var _conHuella = false;

  @override
  void initState() {
    super.initState();
    _revisarHuella();
  }

  Future<void> _revisarHuella() async {
    final disponible =
        Almacen.instancia.preferencia('huella') &&
        await Seguridad.haySesion() &&
        await Seguridad.huellaDisponible();
    if (mounted) setState(() => _conHuella = disponible);
  }

  Future<void> _entrarConHuella() async {
    final resultado = await Seguridad.pedirHuella(
      'Confirma que eres tú para entrar a JFRTrabajos',
    );
    if (!mounted) return;
    if (resultado == ResultadoHuella.aceptada) {
      final rol = await Seguridad.rolGuardado() ?? Rol.trabajador;
      if (mounted) _entrar(rol);
      return;
    }
    final mensaje = switch (resultado) {
      ResultadoHuella.bloqueada =>
        'Demasiados intentos. Espera un momento o usa tu contraseña.',
      ResultadoHuella.sinSensor => 'Este celular no tiene lector de huella.',
      ResultadoHuella.cancelada => null,
      _ => 'No pudimos leer tu huella. Intenta de nuevo.',
    };
    if (mensaje == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  void _entrar(Rol rol) {
    Almacen.instancia.iniciarSesion(rol);
    context.go(rol == Rol.trabajador ? Rutas.tInicio : Rutas.eVacantes);
  }

  void _iniciarSesion() {
    if (_formulario.currentState?.validate() ?? false) {
      _entrar(Rol.trabajador);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            JfrMedidas.e24,
            JfrMedidas.e32,
            JfrMedidas.e24,
            JfrMedidas.e24,
          ),
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: LogoJfr(tamano: 64),
            ),
            const SizedBox(height: JfrMedidas.e24),
            Text('Hola de nuevo', style: textos.headlineMedium),
            const SizedBox(height: JfrMedidas.e8),
            Text(
              'Entra para ver vacantes cerca de ti.',
              style: textos.bodyLarge,
            ),
            const SizedBox(height: JfrMedidas.e24),
            AutofillGroup(
              child: Form(
                key: _formulario,
                child: Column(
                  children: [
                    CampoTexto(
                      etiqueta: 'Celular',
                      pista: '10 dígitos',
                      icono: Icons.phone_outlined,
                      tipoTeclado: TextInputType.phone,
                      autocompletar: const [AutofillHints.telephoneNumber],
                      formateadores: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validador: Validar.celular,
                    ),
                    const SizedBox(height: JfrMedidas.e16),
                    CampoTexto(
                      etiqueta: 'Contraseña',
                      icono: Icons.lock_outline_rounded,
                      oculto: !_verContrasena,
                      accionTeclado: TextInputAction.done,
                      autocompletar: const [AutofillHints.password],
                      validador: Validar.contrasena,
                      sufijo: IconButton(
                        tooltip: _verContrasena
                            ? 'Ocultar contraseña'
                            : 'Mostrar contraseña',
                        onPressed: () =>
                            setState(() => _verContrasena = !_verContrasena),
                        icon: Icon(
                          _verContrasena
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Te enviaríamos un SMS para recuperarla. '
                      '(No disponible en el prototipo)',
                    ),
                  ),
                ),
                child: const Text('Recuperar contraseña'),
              ),
            ),
            const SizedBox(height: JfrMedidas.e8),
            BotonSello(texto: 'Iniciar sesión', alPresionar: _iniciarSesion),
            if (_conHuella) ...[
              const SizedBox(height: JfrMedidas.e12),
              OutlinedButton.icon(
                onPressed: _entrarConHuella,
                icon: const Icon(Icons.fingerprint_rounded, size: 28),
                label: const Text('Entrar con mi huella'),
              ),
            ],
            const SizedBox(height: JfrMedidas.e32),
            const _Separador(texto: 'Probar el prototipo'),
            const SizedBox(height: JfrMedidas.e16),
            OutlinedButton.icon(
              onPressed: () => _entrar(Rol.trabajador),
              icon: const Icon(Icons.handyman_outlined),
              label: const Text('Entrar como trabajador'),
            ),
            const SizedBox(height: JfrMedidas.e12),
            OutlinedButton.icon(
              onPressed: () => _entrar(Rol.empleador),
              icon: const Icon(Icons.storefront_outlined),
              label: const Text('Entrar como empleador'),
            ),
            const SizedBox(height: JfrMedidas.e24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('¿Aún no tienes cuenta?', style: textos.bodyMedium),
                TextButton(
                  onPressed: () => context.push(Rutas.registro),
                  child: const Text('Crear cuenta'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Separador extends StatelessWidget {
  const _Separador({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: JfrMedidas.e12),
          child: Text(
            texto,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: JfrColores.indigo),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
