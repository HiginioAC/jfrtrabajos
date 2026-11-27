import 'package:flutter/material.dart';

import '../tema/colores.dart';
import '../tema/tema.dart';

/// Botón principal de la marca: oro, borde medianoche y sombra "sello"
/// sólida de 3 dp. Al presionarlo baja 3 dp y la sombra desaparece.
class BotonSello extends StatefulWidget {
  const BotonSello({
    super.key,
    required this.texto,
    required this.alPresionar,
    this.icono,
    this.expandido = true,
  });

  final String texto;

  /// Si es `null` el botón se muestra deshabilitado.
  final VoidCallback? alPresionar;
  final IconData? icono;

  /// Ocupa todo el ancho disponible.
  final bool expandido;

  @override
  State<BotonSello> createState() => _BotonSelloState();
}

class _BotonSelloState extends State<BotonSello> {
  static const _duracion = Duration(milliseconds: 120);

  bool _presionado = false;

  bool get _habilitado => widget.alPresionar != null;

  void _cambiar(bool valor) {
    if (!_habilitado || _presionado == valor) return;
    setState(() => _presionado = valor);
  }

  @override
  Widget build(BuildContext context) {
    final estilo = context.jfr;
    final abajo = _presionado ? JfrMedidas.sello : 0.0;
    final colorTexto = _habilitado ? JfrColores.medianoche : JfrColores.indigo;

    final contenido = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icono != null) ...[
          Icon(widget.icono, size: 20, color: colorTexto),
          const SizedBox(width: JfrMedidas.e8),
        ],
        Flexible(
          child: Text(
            widget.texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: colorTexto, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: _habilitado,
      child: FocusableActionDetector(
        enabled: _habilitado,
        mouseCursor: _habilitado
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.alPresionar?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _cambiar(true),
          onTapUp: (_) => _cambiar(false),
          onTapCancel: () => _cambiar(false),
          onTap: widget.alPresionar,
          child: SizedBox(
            width: widget.expandido ? double.infinity : null,
            height: JfrMedidas.altoBotonPrincipal + JfrMedidas.sello,
            child: AnimatedContainer(
              duration: _duracion,
              curve: Curves.easeOut,
              margin: EdgeInsets.only(
                top: abajo,
                bottom: JfrMedidas.sello - abajo,
              ),
              padding: const EdgeInsets.symmetric(horizontal: JfrMedidas.e24),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _habilitado ? JfrColores.oro : JfrColores.oroSuave,
                borderRadius: BorderRadius.circular(JfrMedidas.radioBoton),
                border: Border.all(
                  color: _habilitado ? estilo.colorSello : JfrColores.pizarra,
                  width: JfrMedidas.bordeSello,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _habilitado && !_presionado
                        ? estilo.colorSello
                        : estilo.colorSello.withValues(alpha: 0),
                    offset: Offset(0, JfrMedidas.sello - abajo),
                  ),
                ],
              ),
              child: contenido,
            ),
          ),
        ),
      ),
    );
  }
}
