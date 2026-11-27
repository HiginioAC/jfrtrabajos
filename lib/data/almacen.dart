import 'dart:async';

import 'package:flutter/foundation.dart';

import '../servicios/seguridad.dart';
import '../servicios/ubicacion.dart';
import 'bd/base_datos.dart';
import 'mock.dart';

/// Estado de la app. Las pantallas escuchan los cambios con
/// `ListenableBuilder(listenable: Almacen.instancia, ...)`.
///
/// Al arrancar se llena desde la base de datos local ([BaseDatos]) y cada
/// cambio se guarda de inmediato en SQLite, así los datos sobreviven al
/// cerrar la app.
class Almacen extends ChangeNotifier {
  Almacen._();

  static final instancia = Almacen._();

  final _bd = BaseDatos.instancia;

  Rol rol = Rol.trabajador;

  /// El empleador recién registrado espera la revisión de sus datos.
  bool cuentaEnRevision = false;

  /// Catálogo de vacantes guardado en el teléfono.
  List<Vacante> vacantes = [...Mock.vacantes];

  // --------------------------------------------------------------- Carga

  /// Lee todos los datos de SQLite. Se llama una vez en `main()`.
  Future<void> cargar() async {
    vacantes = await _bd.vacantes(propias: false);
    misVacantes
      ..clear()
      ..addAll(await _bd.vacantes(propias: true));
    postulaciones
      ..clear()
      ..addAll(await _bd.postulaciones());

    final perfil = await _bd.perfil();
    if (perfil != null) {
      nombre = perfil['nombre']! as String;
      oficio = perfil['oficio']! as String;
      zona = perfil['zona']! as String;
      celular = perfil['celular']! as String;
      fotoPerfil = perfil['foto_ruta'] as String?;
    }

    disponibilidad
      ..clear()
      ..addAll(await _bd.disponibilidad());
    _avisosLeidos
      ..clear()
      ..addAll(await _bd.avisosLeidos());
    _preferencias.addAll(await _bd.preferencias());
    notifyListeners();
  }

  /// Si la base de datos falla, la app sigue con los datos de ejemplo.
  void usarDatosDeEjemplo() {
    vacantes = [...Mock.vacantes];
    misVacantes
      ..clear()
      ..addAll(Mock.vacantesEmpleador);
    postulaciones
      ..clear()
      ..addAll(Mock.postulaciones);
    notifyListeners();
  }

  /// Busca una vacante en el catálogo, en las propias o en postulaciones.
  Vacante vacante(String id) {
    for (final v in [...vacantes, ...misVacantes]) {
      if (v.id == id) return v;
    }
    for (final p in postulaciones) {
      if (p.vacante.id == id) return p.vacante;
    }
    return Mock.vacante(id);
  }

  // ---------------------------------------------------------------- Sesión

  void iniciarSesion(Rol nuevoRol, {bool enRevision = false}) {
    rol = nuevoRol;
    cuentaEnRevision = enRevision;
    if (preferencia('huella')) unawaited(Seguridad.guardarSesion(nuevoRol));
    notifyListeners();
  }

  void aprobarCuenta() {
    cuentaEnRevision = false;
    notifyListeners();
  }

  // --------------------------------------------------------- Trabajador

  String nombre = Mock.trabajador.nombre;
  String oficio = Mock.trabajador.oficio;
  String zona = Mock.trabajador.zona;
  String celular = Mock.trabajador.telefono;

  /// Ruta de la foto de perfil tomada con la cámara (o elegida).
  String? fotoPerfil;

  String get primerNombre => nombre.trim().split(' ').first;

  void actualizarPerfil({
    required String nombre,
    required String oficio,
    required String zona,
    required String celular,
  }) {
    this.nombre = nombre.trim();
    this.oficio = oficio.trim();
    this.zona = zona.trim();
    this.celular = celular.trim();
    unawaited(
      _bd.actualizarPerfil({
        'nombre': this.nombre,
        'oficio': this.oficio,
        'zona': this.zona,
        'celular': this.celular,
      }),
    );
    notifyListeners();
  }

  void cambiarFoto(String? ruta) {
    fotoPerfil = ruta;
    unawaited(_bd.actualizarPerfil({'foto_ruta': ruta}));
    notifyListeners();
  }

  // ---------------------------------------------------------- Ubicación

  /// Última ubicación obtenida con el GPS.
  ({double latitud, double longitud})? ubicacion;

  /// Distancia en km desde la ubicación del usuario, o `null` si aún no
  /// se conoce la ubicación o la vacante no tiene coordenadas.
  double? distanciaKm(Vacante v) {
    final u = ubicacion;
    if (u == null || v.latitud == null || v.longitud == null) return null;
    return Ubicacion.distanciaKm(
      u.latitud,
      u.longitud,
      v.latitud!,
      v.longitud!,
    );
  }

  void cambiarUbicacion(double latitud, double longitud) {
    ubicacion = (latitud: latitud, longitud: longitud);
    unawaited(_bd.actualizarPerfil({'latitud': latitud, 'longitud': longitud}));
    notifyListeners();
  }

  void olvidarUbicacion() {
    ubicacion = null;
    notifyListeners();
  }

  // ------------------------------------------------------- Postulaciones

  final List<Postulacion> postulaciones = [];

  /// Postulación activa (no retirada) a una vacante, si existe.
  Postulacion? postulacionDe(String vacanteId) {
    for (final p in postulaciones) {
      if (p.vacante.id == vacanteId && p.estado != EstadoPostulacion.retirada) {
        return p;
      }
    }
    return null;
  }

  List<Postulacion> postulacionesCon(EstadoPostulacion estado) =>
      postulaciones.where((p) => p.estado == estado).toList();

  void postularse(Vacante vacante) {
    final nueva = Postulacion(
      id: 'p${DateTime.now().microsecondsSinceEpoch}',
      vacante: vacante,
      estado: EstadoPostulacion.pendiente,
      fecha: 'Hoy',
    );
    postulaciones.insert(0, nueva);
    unawaited(_bd.guardarPostulacion(nueva));
    notifyListeners();
  }

  void _reemplazar(Postulacion nueva) {
    final i = postulaciones.indexWhere((p) => p.id == nueva.id);
    if (i == -1) return;
    postulaciones[i] = nueva;
    unawaited(_bd.guardarPostulacion(nueva));
    notifyListeners();
  }

  void retirar(Postulacion p) =>
      _reemplazar(p.copyWith(estado: EstadoPostulacion.retirada));

  /// Deshace un cambio dejando la postulación como estaba.
  void restaurar(Postulacion p) => _reemplazar(p);

  bool invitacionVisible = true;

  void descartarInvitacion() {
    invitacionVisible = false;
    notifyListeners();
  }

  final Set<int> disponibilidad = {0, 1, 2, 3, 4, 5};

  void cambiarDisponibilidad(int dia) {
    if (!disponibilidad.remove(dia)) disponibilidad.add(dia);
    unawaited(_bd.guardarDisponibilidad({...disponibilidad}));
    notifyListeners();
  }

  // ---------------------------------------------------------- Empleador

  final List<Vacante> misVacantes = [];
  final List<Postulante> postulantes = [...Mock.postulantes];
  final List<TrabajoEnCurso> trabajos = [...Mock.trabajosEnCurso];
  int contrataciones = 12;

  Vacante? miVacante(String id) {
    for (final v in misVacantes) {
      if (v.id == id) return v;
    }
    return null;
  }

  List<Postulante> postulantesDe(String vacanteId) =>
      postulantes.where((p) => p.vacanteId == vacanteId).toList();

  int get postulantesPendientes =>
      postulantes.where((p) => p.estado == EstadoPostulacion.pendiente).length;

  void publicar(Vacante vacante) {
    misVacantes.insert(0, vacante);
    unawaited(
      _bd.insertarVacante(
        vacante,
        propia: true,
        enCatalogo: false,
        publicadaEn: DateTime.now().toIso8601String(),
      ),
    );
    notifyListeners();
  }

  void cambiarEstadoVacante(Vacante vacante, EstadoVacante estado) {
    final i = misVacantes.indexWhere((v) => v.id == vacante.id);
    if (i == -1) return;
    misVacantes[i] = vacante.copyWith(estado: estado);
    unawaited(_bd.cambiarEstadoVacante(vacante.id, estado));
    notifyListeners();
  }

  void _reemplazarPostulante(Postulante nuevo) {
    final i = postulantes.indexWhere((p) => p.id == nuevo.id);
    if (i == -1) return;
    postulantes[i] = nuevo;
    notifyListeners();
  }

  void decidir(Postulante postulante, EstadoPostulacion estado) =>
      _reemplazarPostulante(postulante.copyWith(estado: estado));

  /// Deshace una decisión dejando al postulante como estaba.
  void restaurarPostulante(Postulante postulante) =>
      _reemplazarPostulante(postulante);

  void finalizarTrabajo(TrabajoEnCurso trabajo) {
    trabajos.removeWhere((t) => t.id == trabajo.id);
    contrataciones++;
    notifyListeners();
  }

  // ---------------------------------------------------------------- Avisos

  final Set<String> _avisosLeidos = {
    for (final a in [...Mock.avisos, ...Mock.avisosEmpleador])
      if (a.leido) a.id,
  };

  List<Aviso> get avisos =>
      rol == Rol.trabajador ? Mock.avisos : Mock.avisosEmpleador;

  bool estaLeido(Aviso aviso) => _avisosLeidos.contains(aviso.id);

  int get avisosSinLeer => avisos.where((a) => !estaLeido(a)).length;

  void marcarLeido(Aviso aviso) {
    if (_avisosLeidos.add(aviso.id)) {
      unawaited(_bd.marcarAvisosLeidos([aviso.id]));
      notifyListeners();
    }
  }

  void marcarTodosLeidos() {
    final ids = avisos.map((a) => a.id);
    _avisosLeidos.addAll(ids);
    unawaited(_bd.marcarAvisosLeidos(ids.toList()));
    notifyListeners();
  }

  // --------------------------------------------------- Avisos al celular

  final Map<String, bool> _preferencias = {...BaseDatos.preferenciasIniciales};

  bool preferencia(String clave) => _preferencias[clave] ?? false;

  void cambiarPreferencia(String clave, bool valor) {
    _preferencias[clave] = valor;
    unawaited(_bd.guardarPreferencia(clave, valor));
    notifyListeners();
  }
}
