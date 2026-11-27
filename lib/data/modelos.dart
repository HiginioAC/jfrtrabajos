/// Modelos simples del prototipo (sin backend).
library;

enum Rol { trabajador, empleador }

enum EstadoPostulacion { pendiente, aceptada, rechazada, retirada }

enum EstadoVacante { abierta, cerrada }

class Vacante {
  const Vacante({
    required this.id,
    required this.titulo,
    required this.categoria,
    required this.empleador,
    required this.zona,
    required this.puestos,
    required this.pago,
    required this.descripcion,
    required this.fecha,
    required this.horario,
    this.periodoPago = 'día',
    this.empleadorRevisado = true,
    this.requisitos = const [],
    this.estado = EstadoVacante.abierta,
    this.latitud,
    this.longitud,
  });

  final String id;
  final String titulo;
  final String categoria;
  final String empleador;
  final bool empleadorRevisado;
  final String zona;
  final int puestos;

  /// Pago en pesos, sin centavos.
  final int pago;
  final String periodoPago;
  final String descripcion;
  final String fecha;
  final String horario;
  final List<String> requisitos;
  final EstadoVacante estado;

  /// Coordenadas del lugar de trabajo (para ordenar por distancia).
  final double? latitud;
  final double? longitud;

  Vacante copyWith({EstadoVacante? estado}) => Vacante(
    id: id,
    titulo: titulo,
    categoria: categoria,
    empleador: empleador,
    empleadorRevisado: empleadorRevisado,
    zona: zona,
    puestos: puestos,
    pago: pago,
    periodoPago: periodoPago,
    descripcion: descripcion,
    fecha: fecha,
    horario: horario,
    requisitos: requisitos,
    estado: estado ?? this.estado,
    latitud: latitud,
    longitud: longitud,
  );
}

class Postulacion {
  const Postulacion({
    required this.id,
    required this.vacante,
    required this.estado,
    required this.fecha,
    this.telefonoEmpleador = '9191234567',
  });

  final String id;
  final Vacante vacante;
  final EstadoPostulacion estado;
  final String fecha;
  final String telefonoEmpleador;

  Postulacion copyWith({EstadoPostulacion? estado}) => Postulacion(
    id: id,
    vacante: vacante,
    estado: estado ?? this.estado,
    fecha: fecha,
    telefonoEmpleador: telefonoEmpleador,
  );
}

class Aviso {
  const Aviso({
    required this.id,
    required this.titulo,
    required this.mensaje,
    required this.hace,
    this.leido = false,
    this.esInvitacion = false,
  });

  final String id;
  final String titulo;
  final String mensaje;
  final String hace;
  final bool leido;
  final bool esInvitacion;
}

class Postulante {
  const Postulante({
    required this.id,
    required this.nombre,
    required this.oficio,
    required this.calificacion,
    required this.trabajosHechos,
    required this.vacanteId,
    this.estado = EstadoPostulacion.pendiente,
  });

  final String id;
  final String nombre;
  final String oficio;
  final double calificacion;
  final int trabajosHechos;
  final String vacanteId;
  final EstadoPostulacion estado;

  String get iniciales =>
      nombre.split(' ').take(2).map((p) => p.isEmpty ? '' : p[0]).join();

  Postulante copyWith({EstadoPostulacion? estado}) => Postulante(
    id: id,
    nombre: nombre,
    oficio: oficio,
    calificacion: calificacion,
    trabajosHechos: trabajosHechos,
    vacanteId: vacanteId,
    estado: estado ?? this.estado,
  );
}

class TrabajoEnCurso {
  const TrabajoEnCurso({
    required this.id,
    required this.vacante,
    required this.trabajador,
    required this.inicio,
    required this.progreso,
  });

  final String id;
  final Vacante vacante;
  final String trabajador;
  final String inicio;

  /// Entre 0 y 1.
  final double progreso;
}

/// Formatea un pago en pesos: 1200 → "$1,200".
String formatearPago(int pesos) {
  final digitos = pesos.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digitos[i]);
  }
  return '\$$buffer';
}
