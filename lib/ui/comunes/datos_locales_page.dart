import 'package:flutter/material.dart';

import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../data/almacen.dart';
import '../../data/bd/base_datos.dart';
import '../../servicios/seguridad.dart';

/// Muestra qué guarda la app en el teléfono: tablas de SQLite con su
/// número de registros y la sesión cifrada (token enmascarado).
class DatosLocalesPage extends StatefulWidget {
  const DatosLocalesPage({super.key});

  @override
  State<DatosLocalesPage> createState() => _DatosLocalesPageState();
}

class _DatosLocalesPageState extends State<DatosLocalesPage> {
  late Future<_Datos> _datos = _leer();

  Future<_Datos> _leer() async {
    final bd = BaseDatos.instancia;
    return _Datos(
      ruta: await bd.ruta(),
      conteos: await bd.conteos(),
      sesion: await Seguridad.resumen(),
    );
  }

  Future<void> _verTabla(String tabla) async {
    final filas = await BaseDatos.instancia.filas(tabla);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => _HojaTabla(tabla: tabla, filas: filas),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final ubicacion = Almacen.instancia.ubicacion;

    return Scaffold(
      appBar: AppBar(title: const Text('Datos en este teléfono')),
      body: FutureBuilder<_Datos>(
        future: _datos,
        builder: (context, foto) {
          final datos = foto.data;
          if (datos == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: () async {
              setState(() => _datos = _leer());
              await _datos;
            },
            child: ListView(
              padding: const EdgeInsets.all(JfrMedidas.e16),
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(JfrMedidas.e12),
                      child: Image.asset(
                        'assets/imagenes/logo_jfr.png',
                        width: 56,
                        height: 56,
                      ),
                    ),
                    const SizedBox(width: JfrMedidas.e12),
                    Expanded(
                      child: Text(
                        'Lo que JFRTrabajos guarda en tu celular para '
                        'funcionar sin internet.',
                        style: textos.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: JfrMedidas.e24),
                Text('Base de datos SQLite', style: textos.titleLarge),
                const SizedBox(height: JfrMedidas.e4),
                Text(
                  '${BaseDatos.nombreArchivo} · versión ${BaseDatos.version}',
                  style: textos.bodySmall,
                ),
                SelectableText(
                  datos.ruta,
                  style: textos.bodySmall?.copyWith(color: JfrColores.indigo),
                ),
                const SizedBox(height: JfrMedidas.e8),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final t in BaseDatos.tablas)
                        ListTile(
                          leading: const Icon(Icons.table_chart_outlined),
                          title: Text(t),
                          subtitle: Text(
                            datos.conteos[t] == 1
                                ? '1 registro'
                                : '${datos.conteos[t]} registros',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _verTabla(t),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: JfrMedidas.e24),
                Text('Sesión cifrada', style: textos.titleLarge),
                const SizedBox(height: JfrMedidas.e4),
                Text(
                  'flutter_secure_storage · Android Keystore',
                  style: textos.bodySmall,
                ),
                const SizedBox(height: JfrMedidas.e8),
                Card(
                  child: Column(
                    children: [
                      for (final e in datos.sesion.entries)
                        ListTile(
                          leading: const Icon(Icons.lock_outline_rounded),
                          title: Text(e.key),
                          subtitle: Text(e.value),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: JfrMedidas.e24),
                Text('Última ubicación (GPS)', style: textos.titleLarge),
                const SizedBox(height: JfrMedidas.e8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.gps_fixed_rounded),
                    title: Text(
                      ubicacion == null
                          ? 'Aún no se ha usado el GPS'
                          : '${ubicacion.latitud.toStringAsFixed(5)}, '
                                '${ubicacion.longitud.toStringAsFixed(5)}',
                    ),
                    subtitle: const Text(
                      'Se usa solo para ordenar vacantes por distancia.',
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Datos {
  const _Datos({
    required this.ruta,
    required this.conteos,
    required this.sesion,
  });

  final String ruta;
  final Map<String, int> conteos;
  final Map<String, String> sesion;
}

class _HojaTabla extends StatelessWidget {
  const _HojaTabla({required this.tabla, required this.filas});

  final String tabla;
  final List<Map<String, Object?>> filas;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final columnas = filas.isEmpty ? <String>[] : filas.first.keys.toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        JfrMedidas.e16,
        0,
        JfrMedidas.e16,
        JfrMedidas.e24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SELECT * FROM $tabla', style: textos.titleMedium),
          const SizedBox(height: JfrMedidas.e12),
          if (filas.isEmpty)
            const Text('La tabla está vacía.')
          else
            Flexible(
              child: SingleChildScrollView(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowHeight: 40,
                    dataRowMinHeight: 36,
                    dataRowMaxHeight: 52,
                    columns: [
                      for (final c in columnas) DataColumn(label: Text(c)),
                    ],
                    rows: [
                      for (final f in filas)
                        DataRow(
                          cells: [
                            for (final c in columnas)
                              DataCell(
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 220,
                                  ),
                                  child: Text(
                                    '${f[c] ?? 'NULL'}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
