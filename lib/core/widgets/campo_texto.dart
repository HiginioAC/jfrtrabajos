import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Campo de formulario con etiqueta visible que se valida al salir de él.
class CampoTexto extends StatelessWidget {
  const CampoTexto({
    super.key,
    required this.etiqueta,
    this.pista,
    this.ayuda,
    this.controlador,
    this.valorInicial,
    this.validador,
    this.alCambiar,
    this.icono,
    this.sufijo,
    this.tipoTeclado,
    this.accionTeclado = TextInputAction.next,
    this.oculto = false,
    this.lineas = 1,
    this.formateadores,
    this.autocompletar,
    this.habilitado = true,
  });

  final String etiqueta;

  /// Solo para indicar el formato esperado, p. ej. "10 dígitos".
  final String? pista;
  final String? ayuda;
  final TextEditingController? controlador;
  final String? valorInicial;
  final FormFieldValidator<String>? validador;
  final ValueChanged<String>? alCambiar;
  final IconData? icono;

  /// Widget al final del campo, p. ej. el botón para mostrar la contraseña.
  final Widget? sufijo;
  final TextInputType? tipoTeclado;
  final TextInputAction accionTeclado;
  final bool oculto;
  final int lineas;
  final List<TextInputFormatter>? formateadores;
  final Iterable<String>? autocompletar;
  final bool habilitado;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controlador,
      initialValue: controlador == null ? valorInicial : null,
      validator: validador,
      onChanged: alCambiar,
      autovalidateMode: AutovalidateMode.onUnfocus,
      keyboardType: lineas > 1 ? TextInputType.multiline : tipoTeclado,
      textInputAction: lineas > 1 ? TextInputAction.newline : accionTeclado,
      obscureText: oculto,
      minLines: lineas > 1 ? lineas : null,
      maxLines: oculto ? 1 : lineas,
      inputFormatters: formateadores,
      autofillHints: autocompletar,
      enabled: habilitado,
      decoration: InputDecoration(
        labelText: etiqueta,
        hintText: pista,
        helperText: ayuda,
        prefixIcon: icono == null ? null : Icon(icono),
        suffixIcon: sufijo,
        alignLabelWithHint: lineas > 1,
      ),
    );
  }
}
