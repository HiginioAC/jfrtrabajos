import 'package:flutter/material.dart';

import '../tema/tema.dart';
import 'logo_jfr.dart';

/// AppBar de la marca: logo junto al título.
class BarraJfr extends StatelessWidget implements PreferredSizeWidget {
  const BarraJfr({
    super.key,
    required this.titulo,
    this.acciones,
    this.mostrarLogo = true,
    this.inferior,
  });

  final String titulo;
  final List<Widget>? acciones;
  final bool mostrarLogo;

  /// Por ejemplo, un [TabBar].
  final PreferredSizeWidget? inferior;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (inferior?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        children: [
          if (mostrarLogo) ...[
            const LogoJfr(tamano: 32),
            const SizedBox(width: JfrMedidas.e12),
          ],
          Flexible(child: Text(titulo, overflow: TextOverflow.ellipsis)),
        ],
      ),
      actions: [
        ...?acciones,
        const SizedBox(width: JfrMedidas.e4),
      ],
      bottom: inferior,
    );
  }
}
