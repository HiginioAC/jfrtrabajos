import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/modelos.dart';
import 'registro_rol_page.dart';
import 'validadores.dart';

/// Crear cuenta, paso 2: formulario según el rol elegido.
class RegistroDatosPage extends StatefulWidget {
  const RegistroDatosPage({super.key, required this.rol});

  final Rol rol;

  @override
  State<RegistroDatosPage> createState() => _RegistroDatosPageState();
}

class _RegistroDatosPageState extends State<RegistroDatosPage> {
  final _formulario = GlobalKey<FormState>();
  final _contrasena = TextEditingController();
  var _verContrasena = false;

  bool get _esEmpleador => widget.rol == Rol.empleador;

  @override
  void dispose() {
    _contrasena.dispose();
    super.dispose();
  }

  void _crearCuenta() {
    if (!(_formulario.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Revisa los campos marcados en rojo.')),
        );
      return;
    }

    Almacen.instancia.iniciarSesion(widget.rol, enRevision: _esEmpleador);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _esEmpleador
                ? 'Cuenta creada. Revisaremos tus datos.'
                : '¡Bienvenido! Tu cuenta está lista.',
          ),
        ),
      );
    context.go(_esEmpleador ? Rutas.eRevision : Rutas.tInicio);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    const espacio = SizedBox(height: JfrMedidas.e16);

    return Scaffold(
      appBar: const BarraJfr(titulo: 'Crear cuenta', mostrarLogo: false),
      body: Form(
        key: _formulario,
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.all(JfrMedidas.e24),
            children: [
              const IndicadorPaso(paso: 2, de: 2),
              const SizedBox(height: JfrMedidas.e24),
              Text(
                _esEmpleador ? 'Datos de quien contrata' : 'Tus datos',
                style: textos.headlineMedium,
              ),
              const SizedBox(height: JfrMedidas.e8),
              Text(
                _esEmpleador
                    ? 'Revisamos cada cuenta para que los trabajadores '
                          'confíen en tus vacantes.'
                    : 'Los empleadores verán tu nombre y tu oficio.',
                style: textos.bodyLarge,
              ),
              const SizedBox(height: JfrMedidas.e24),
              if (_esEmpleador) ...[
                CampoTexto(
                  etiqueta: 'Nombre del negocio',
                  ayuda: 'Si contratas como persona, escribe tu nombre.',
                  icono: Icons.storefront_outlined,
                  autocompletar: const [AutofillHints.organizationName],
                  validador: Validar.requerido('el nombre del negocio'),
                ),
                espacio,
              ],
              CampoTexto(
                etiqueta: _esEmpleador
                    ? 'Nombre de contacto'
                    : 'Nombre completo',
                icono: Icons.person_outline_rounded,
                autocompletar: const [AutofillHints.name],
                validador: Validar.nombre,
              ),
              espacio,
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
              espacio,
              CampoTexto(
                etiqueta: 'Correo (opcional)',
                pista: 'nombre@correo.com',
                icono: Icons.mail_outline_rounded,
                tipoTeclado: TextInputType.emailAddress,
                autocompletar: const [AutofillHints.email],
                validador: Validar.correoOpcional,
              ),
              espacio,
              if (!_esEmpleador) ...[
                CampoTexto(
                  etiqueta: 'Oficio principal',
                  pista: 'Ej. albañil, limpieza, mesero',
                  icono: Icons.handyman_outlined,
                  autocompletar: const [AutofillHints.jobTitle],
                  validador: Validar.requerido('tu oficio principal'),
                ),
                espacio,
              ],
              CampoTexto(
                etiqueta: _esEmpleador
                    ? 'Zona del negocio'
                    : 'Zona donde vives',
                pista: 'Colonia o alcaldía',
                icono: Icons.place_outlined,
                autocompletar: const [AutofillHints.addressCity],
                validador: Validar.requerido('tu zona'),
              ),
              espacio,
              CampoTexto(
                etiqueta: 'Contraseña',
                ayuda: 'Al menos 6 caracteres.',
                icono: Icons.lock_outline_rounded,
                controlador: _contrasena,
                oculto: !_verContrasena,
                autocompletar: const [AutofillHints.newPassword],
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
              espacio,
              CampoTexto(
                etiqueta: 'Confirmar contraseña',
                icono: Icons.lock_outline_rounded,
                oculto: !_verContrasena,
                accionTeclado: TextInputAction.done,
                validador: (v) => v != _contrasena.text
                    ? 'Las contraseñas no coinciden.'
                    : null,
              ),
              const SizedBox(height: JfrMedidas.e8),
              const _AceptarTerminos(),
              const SizedBox(height: JfrMedidas.e24),
              BotonSello(texto: 'Crear cuenta', alPresionar: _crearCuenta),
            ],
          ),
        ),
      ),
    );
  }
}

/// Casilla obligatoria de términos, validada dentro del [Form].
class _AceptarTerminos extends StatelessWidget {
  const _AceptarTerminos();

  @override
  Widget build(BuildContext context) {
    return FormField<bool>(
      initialValue: false,
      validator: (v) =>
          v == true ? null : 'Necesitas aceptar los términos para continuar.',
      builder: (campo) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckboxListTile(
            value: campo.value,
            onChanged: (v) {
              campo.didChange(v);
              campo.validate();
            },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            activeColor: JfrColores.medianoche,
            checkColor: JfrColores.oro,
            side: const BorderSide(color: JfrColores.pizarra, width: 2),
            title: Text(
              'Acepto los términos y el aviso de privacidad',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          if (campo.hasError)
            Padding(
              padding: const EdgeInsets.only(left: JfrMedidas.e12),
              child: Text(
                campo.errorText!,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: JfrColores.error),
              ),
            ),
        ],
      ),
    );
  }
}
