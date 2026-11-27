import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema.dart';
import '../../core/widgets/widgets.dart';
import '../../data/almacen.dart';
import '../../data/mock.dart';
import '../../servicios/ubicacion.dart';

/// Inicio del trabajador: cabecera oscura con buscador y categorías,
/// invitación y lista de vacantes en tarjetas boleta.
class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  static const _altoBuscador = 52.0;
  static const _altoChips = 48.0;
  static const _altoInferior =
      _altoBuscador + JfrMedidas.e12 + _altoChips + JfrMedidas.e16;

  final _busqueda = TextEditingController();
  var _categoria = 0;

  /// Ordenar por distancia con el GPS.
  var _cercania = false;
  var _buscandoUbicacion = false;

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  List<Vacante> get _filtradas {
    final consulta = _normalizar(_busqueda.text);
    final categoria = Mock.categorias[_categoria];
    final almacen = Almacen.instancia;
    final lista = almacen.vacantes.where((v) {
      if (v.estado != EstadoVacante.abierta) return false;
      if (_categoria != 0 && v.categoria != categoria) return false;
      if (consulta.isEmpty) return true;
      return _normalizar('${v.titulo} ${v.zona} ${v.empleador} ${v.categoria}')
          .contains(consulta);
    }).toList();
    if (_cercania && almacen.ubicacion != null) {
      lista.sort(
        (a, b) => (almacen.distanciaKm(a) ?? double.infinity).compareTo(
          almacen.distanciaKm(b) ?? double.infinity,
        ),
      );
    }
    return lista;
  }

  Future<void> _activarCercania() async {
    setState(() => _buscandoUbicacion = true);
    ProblemaUbicacion? problema;
    final posicion = await Ubicacion.actual(alFallar: (p) => problema = p);
    if (!mounted) return;
    setState(() => _buscandoUbicacion = false);
    if (posicion == null) {
      _avisarProblema(problema ?? ProblemaUbicacion.error);
      return;
    }
    Almacen.instancia.cambiarUbicacion(posicion.latitud, posicion.longitud);
    setState(() => _cercania = true);
  }

  void _avisarProblema(ProblemaUbicacion problema) {
    final mensaje = switch (problema) {
      ProblemaUbicacion.gpsApagado =>
        'Activa la ubicación de tu celular para ver las vacantes cercanas.',
      ProblemaUbicacion.permisoNegado =>
        'Sin permiso de ubicación no podemos ordenar por cercanía.',
      ProblemaUbicacion.permisoNegadoSiempre =>
        'El permiso de ubicación está bloqueado. Actívalo en Ajustes.',
      ProblemaUbicacion.error => 'No pudimos obtener tu ubicación.',
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensaje),
          action: problema == ProblemaUbicacion.permisoNegadoSiempre
              ? const SnackBarAction(
                  label: 'Ajustes',
                  onPressed: Ubicacion.abrirAjustes,
                )
              : null,
        ),
      );
  }

  static String _normalizar(String texto) {
    const con = 'áéíóúüñ';
    const sin = 'aeiouun';
    var r = texto.toLowerCase().trim();
    for (var i = 0; i < con.length; i++) {
      r = r.replaceAll(con[i], sin[i]);
    }
    return r;
  }

  void _limpiarFiltros() {
    _busqueda.clear();
    setState(() => _categoria = 0);
  }

  Future<void> _actualizar() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Vacantes actualizadas.')));
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final almacen = Almacen.instancia;
    final vacantes = _filtradas;
    final sinFiltros = _categoria == 0 && _busqueda.text.isEmpty;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _actualizar,
        edgeOffset:
            MediaQuery.paddingOf(context).top + kToolbarHeight + _altoInferior,
        child: ListenableBuilder(
          listenable: almacen,
          builder: (context, _) => CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              _cabecera(textos, almacen),
              if (almacen.invitacionVisible && sinFiltros)
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    JfrMedidas.e16,
                    JfrMedidas.e16,
                    JfrMedidas.e16,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(child: _Invitacion()),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  JfrMedidas.e16,
                  JfrMedidas.e24,
                  JfrMedidas.e16,
                  JfrMedidas.e12,
                ),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          !sinFiltros
                              ? 'Resultados'
                              : _cercania
                              ? 'Las más cercanas a ti'
                              : 'Vacantes cerca de ti',
                          style: textos.titleLarge,
                        ),
                      ),
                      Text(
                        vacantes.length == 1
                            ? '1 disponible'
                            : '${vacantes.length} disponibles',
                        style: textos.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  JfrMedidas.e16,
                  0,
                  JfrMedidas.e16,
                  JfrMedidas.e12,
                ),
                sliver: SliverToBoxAdapter(
                  child: _BarraCercania(
                    activa: _cercania && almacen.ubicacion != null,
                    buscando: _buscandoUbicacion,
                    alActivar: _activarCercania,
                    alQuitar: () => setState(() => _cercania = false),
                  ),
                ),
              ),
              if (vacantes.isEmpty)
                SliverToBoxAdapter(
                  child: EstadoVacio(
                    icono: Icons.search_off_rounded,
                    titulo: 'No encontramos vacantes',
                    mensaje: 'Prueba con otra palabra o elige otra categoría.',
                    textoAccion: 'Ver todas las vacantes',
                    alPresionar: _limpiarFiltros,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    JfrMedidas.e16,
                    0,
                    JfrMedidas.e16,
                    JfrMedidas.e24,
                  ),
                  sliver: SliverList.separated(
                    itemCount: vacantes.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: JfrMedidas.e12),
                    itemBuilder: (context, i) => TarjetaBoleta(
                      vacante: vacantes[i],
                      distanciaKm: _cercania
                          ? almacen.distanciaKm(vacantes[i])
                          : null,
                      alTocar: () =>
                          context.push(Rutas.tVacante(vacantes[i].id)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cabecera(TextTheme textos, Almacen almacen) {
    final sinLeer = almacen.avisosSinLeer;

    return SliverAppBar(
      pinned: true,
      backgroundColor: JfrColores.medianocheProfundo,
      foregroundColor: JfrColores.crema,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(JfrMedidas.e24),
        ),
      ),
      title: Row(
        children: [
          const LogoJfr(tamano: 36),
          const SizedBox(width: JfrMedidas.e12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Hola, ${almacen.primerNombre}',
                  style: textos.titleLarge?.copyWith(color: JfrColores.crema),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '¿Qué trabajo buscas hoy?',
                  style: textos.bodySmall?.copyWith(color: JfrColores.crema),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: sinLeer > 0 ? 'Avisos, $sinLeer sin leer' : 'Avisos',
          color: JfrColores.crema,
          onPressed: () => StatefulNavigationShell.of(context).goBranch(2),
          icon: Badge(
            isLabelVisible: sinLeer > 0,
            backgroundColor: JfrColores.oro,
            child: const Icon(Icons.notifications_outlined),
          ),
        ),
        const SizedBox(width: JfrMedidas.e4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(_altoInferior),
        child: Padding(
          padding: const EdgeInsets.only(bottom: JfrMedidas.e16),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: JfrMedidas.e16),
                child: SizedBox(
                  height: _altoBuscador,
                  child: TextField(
                    controller: _busqueda,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    style: textos.bodyLarge,
                    decoration: InputDecoration(
                      hintText: 'Buscar trabajo, zona o empleador',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _busqueda.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Borrar búsqueda',
                              onPressed: () {
                                _busqueda.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                      contentPadding: EdgeInsets.zero,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          JfrMedidas.radioCampo,
                        ),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          JfrMedidas.radioCampo,
                        ),
                        borderSide: const BorderSide(
                          color: JfrColores.oro,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: JfrMedidas.e12),
              SizedBox(
                height: _altoChips,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: JfrMedidas.e16,
                  ),
                  itemCount: Mock.categorias.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: JfrMedidas.e8),
                  itemBuilder: (context, i) => Center(
                    child: ChoiceChip(
                      label: Text(Mock.categorias[i]),
                      selected: _categoria == i,
                      onSelected: (_) => setState(() => _categoria = i),
                    ),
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

class _Invitacion extends StatelessWidget {
  const _Invitacion();

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final vacante = Mock.vacante('v4');

    return Container(
      padding: const EdgeInsets.fromLTRB(
        JfrMedidas.e16,
        JfrMedidas.e16,
        JfrMedidas.e4,
        JfrMedidas.e16,
      ),
      decoration: BoxDecoration(
        color: JfrColores.oroSuave,
        borderRadius: BorderRadius.circular(JfrMedidas.radioTarjeta),
        border: Border.all(color: JfrColores.oro),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: JfrColores.medianoche,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mail_outline_rounded,
              color: JfrColores.oro,
              size: 22,
            ),
          ),
          const SizedBox(width: JfrMedidas.e12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Te invitaron a postularte', style: textos.titleMedium),
                const SizedBox(height: JfrMedidas.e4),
                Text(
                  '${vacante.empleador} quiere que trabajes en '
                  '"${vacante.titulo}".',
                  style: textos.bodyMedium,
                ),
                const SizedBox(height: JfrMedidas.e12),
                FilledButton.icon(
                  onPressed: () => context.push(Rutas.tVacante(vacante.id)),
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('Ver invitación'),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Descartar invitación',
            onPressed: Almacen.instancia.descartarInvitacion,
            icon: const Icon(Icons.close_rounded, color: JfrColores.indigo),
          ),
        ],
      ),
    );
  }
}

/// Botón para ordenar por cercanía (pide el GPS) o aviso de que la lista
/// ya está ordenada por distancia.
class _BarraCercania extends StatelessWidget {
  const _BarraCercania({
    required this.activa,
    required this.buscando,
    required this.alActivar,
    required this.alQuitar,
  });

  final bool activa;
  final bool buscando;
  final VoidCallback alActivar;
  final VoidCallback alQuitar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final ubicacion = Almacen.instancia.ubicacion;

    if (!activa || ubicacion == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: buscando ? null : alActivar,
          icon: buscando
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location_rounded),
          label: Text(
            buscando ? 'Buscando tu ubicación…' : 'Ver las más cercanas a mí',
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(
        JfrMedidas.e12,
        JfrMedidas.e8,
        JfrMedidas.e4,
        JfrMedidas.e8,
      ),
      decoration: BoxDecoration(
        color: JfrColores.indigoSuave,
        borderRadius: BorderRadius.circular(JfrMedidas.radioCampo),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.gps_fixed_rounded,
            size: 20,
            color: JfrColores.medianoche,
          ),
          const SizedBox(width: JfrMedidas.e8),
          Expanded(
            child: Text(
              'Ordenadas por distancia desde tu ubicación\n'
              '${ubicacion.latitud.toStringAsFixed(4)}, '
              '${ubicacion.longitud.toStringAsFixed(4)}',
              style: textos.bodySmall?.copyWith(color: JfrColores.medianoche),
            ),
          ),
          TextButton(onPressed: alQuitar, child: const Text('Quitar')),
        ],
      ),
    );
  }
}
