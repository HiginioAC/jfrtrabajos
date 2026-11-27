import 'modelos.dart';

export 'modelos.dart';

/// Datos de ejemplo en memoria.
abstract final class Mock {
  static const categorias = [
    'Todas',
    'Albañilería',
    'Limpieza',
    'Mudanzas',
    'Jardinería',
    'Eventos',
    'Pintura',
  ];

  static const vacantes = <Vacante>[
    Vacante(
      id: 'v1',
      titulo: 'Ayudante de albañil para barda',
      categoria: 'Albañilería',
      empleador: 'Constructora Ríos',
      zona: 'Centro',
      puestos: 2,
      pago: 450,
      fecha: 'Lun 27 oct',
      horario: '8:00 – 17:00',
      descripcion:
          'Apoyo en el levantamiento de una barda de block de 12 metros. '
          'Acarreo de material, preparación de mezcla y limpieza al final '
          'del día.',
      requisitos: [
        'Experiencia básica en obra',
        'Botas de seguridad',
        'Disponibilidad 3 días',
      ],
    ),
    Vacante(
      id: 'v2',
      titulo: 'Limpieza profunda de oficina',
      categoria: 'Limpieza',
      empleador: 'Despacho Morales',
      zona: 'Barrio Guadalupe',
      puestos: 1,
      pago: 380,
      fecha: 'Mié 29 oct',
      horario: '9:00 – 15:00',
      descripcion:
          'Limpieza general de una oficina de 80 m²: pisos, ventanas, '
          'cocineta y baños. Se proporcionan los productos.',
      requisitos: ['Puntualidad', 'Referencias de trabajos anteriores'],
    ),
    Vacante(
      id: 'v3',
      titulo: 'Carga y descarga de mudanza',
      categoria: 'Mudanzas',
      empleador: 'Laura Méndez',
      empleadorRevisado: false,
      zona: 'Barrio Lindavista',
      puestos: 3,
      pago: 1200,
      periodoPago: 'trabajo',
      fecha: 'Sáb 1 nov',
      horario: '7:00 – 13:00',
      descripcion:
          'Mudanza de un departamento de dos recámaras a un segundo piso '
          'sin elevador. El camión ya está contratado.',
      requisitos: ['Buena condición física', 'Trabajo en equipo'],
    ),
    Vacante(
      id: 'v4',
      titulo: 'Poda y limpieza de jardín',
      categoria: 'Jardinería',
      empleador: 'Residencial Los Pinos',
      zona: 'Barrio Nuevo',
      puestos: 1,
      pago: 520,
      fecha: 'Vie 31 oct',
      horario: '8:00 – 14:00',
      descripcion:
          'Poda de setos, corte de pasto y retiro de hojas en un jardín '
          'de 200 m². Herramienta incluida.',
      requisitos: ['Experiencia en jardinería'],
    ),
    Vacante(
      id: 'v5',
      titulo: 'Mesero para evento de fin de semana',
      categoria: 'Eventos',
      empleador: 'Banquetes Aurora',
      zona: 'Barrio Lacantún',
      puestos: 4,
      pago: 600,
      fecha: 'Sáb 8 nov',
      horario: '16:00 – 00:00',
      descripcion:
          'Servicio de meseros para una boda de 150 invitados. Se requiere '
          'camisa blanca y pantalón negro.',
      requisitos: ['Experiencia en eventos', 'Camisa blanca y pantalón negro'],
    ),
    Vacante(
      id: 'v6',
      titulo: 'Pintor para fachada',
      categoria: 'Pintura',
      empleador: 'Constructora Ríos',
      zona: 'Barrio Nuevo México',
      puestos: 2,
      pago: 550,
      fecha: 'Mar 4 nov',
      horario: '8:00 – 16:00',
      descripcion:
          'Pintura de fachada de casa de dos niveles. Incluye resanado '
          'menor y aplicación de sellador.',
      requisitos: ['Experiencia en alturas', 'Herramienta propia (deseable)'],
      estado: EstadoVacante.cerrada,
    ),
    Vacante(
      id: 'v7',
      titulo: 'Pintura de recámara y pasillo',
      categoria: 'Pintura',
      empleador: 'Andrea Salinas',
      empleadorRevisado: false,
      zona: 'Barrio Guadalupe',
      puestos: 1,
      pago: 900,
      periodoPago: 'trabajo',
      fecha: 'Dom 2 nov',
      horario: '9:00 – 15:00',
      descripcion:
          'Pintar una recámara y un pasillo (aprox. 40 m² de muro). '
          'La pintura y los rodillos ya están comprados.',
      requisitos: ['Experiencia en pintura de interiores', 'Trabajo limpio'],
    ),
  ];

  static Vacante vacante(String id) => vacantes.firstWhere((v) => v.id == id);

  static final postulaciones = <Postulacion>[
    Postulacion(
      id: 'p1',
      vacante: vacantes[0],
      estado: EstadoPostulacion.aceptada,
      fecha: 'Hace 2 días',
    ),
    Postulacion(
      id: 'p2',
      vacante: vacantes[1],
      estado: EstadoPostulacion.pendiente,
      fecha: 'Ayer',
    ),
    Postulacion(
      id: 'p3',
      vacante: vacantes[4],
      estado: EstadoPostulacion.pendiente,
      fecha: 'Hoy',
    ),
    Postulacion(
      id: 'p4',
      vacante: vacantes[2],
      estado: EstadoPostulacion.rechazada,
      fecha: 'Hace 5 días',
    ),
    Postulacion(
      id: 'p5',
      vacante: vacantes[5],
      estado: EstadoPostulacion.retirada,
      fecha: 'Hace 1 semana',
    ),
  ];

  static const avisos = <Aviso>[
    Aviso(
      id: 'a1',
      titulo: 'Te invitaron a postularte',
      mensaje: 'Residencial Los Pinos te invita a "Poda y limpieza de jardín".',
      hace: 'Hace 10 min',
      esInvitacion: true,
    ),
    Aviso(
      id: 'a2',
      titulo: '¡Te aceptaron!',
      mensaje:
          'Constructora Ríos aceptó tu postulación a "Ayudante de albañil".',
      hace: 'Hace 2 h',
    ),
    Aviso(
      id: 'a3',
      titulo: 'Nueva vacante cerca de ti',
      mensaje: 'Banquetes Aurora busca meseros en el Barrio Lacantún.',
      hace: 'Ayer',
      leido: true,
    ),
    Aviso(
      id: 'a4',
      titulo: 'Recuerda completar tu perfil',
      mensaje: 'Los perfiles completos reciben más invitaciones.',
      hace: 'Hace 3 días',
      leido: true,
    ),
  ];

  static const avisosEmpleador = <Aviso>[
    Aviso(
      id: 'ae1',
      titulo: 'Nuevo postulante',
      mensaje: 'Carlos Pérez se postuló a "Ayudante de albañil para barda".',
      hace: 'Hace 5 min',
    ),
    Aviso(
      id: 'ae2',
      titulo: 'Trabajo por finalizar',
      mensaje: 'Recuerda finalizar y reseñar "Reparación de banqueta".',
      hace: 'Hace 1 h',
    ),
    Aviso(
      id: 'ae3',
      titulo: 'Tu cuenta fue aprobada',
      mensaje: 'Ya puedes publicar vacantes y contratar.',
      hace: 'Hace 2 semanas',
      leido: true,
    ),
  ];

  /// Vacantes publicadas por el empleador de ejemplo (Constructora Ríos).
  static final vacantesEmpleador = <Vacante>[
    vacantes[0],
    const Vacante(
      id: 'e2',
      titulo: 'Limpieza final de obra',
      categoria: 'Limpieza',
      empleador: 'Constructora Ríos',
      zona: 'Centro',
      puestos: 2,
      pago: 400,
      fecha: 'Jue 30 oct',
      horario: '8:00 – 15:00',
      descripcion:
          'Retiro de escombro fino, limpieza de pisos y ventanas al terminar '
          'una remodelación de local comercial.',
      requisitos: ['Guantes y cubrebocas', 'Puntualidad'],
    ),
    const Vacante(
      id: 'e3',
      titulo: 'Acarreo de material a segundo piso',
      categoria: 'Mudanzas',
      empleador: 'Constructora Ríos',
      zona: 'Barrio Nuevo México',
      puestos: 3,
      pago: 1000,
      periodoPago: 'trabajo',
      fecha: 'Vie 31 oct',
      horario: '7:00 – 12:00',
      descripcion:
          'Subir bultos de cemento y block a un segundo piso por escalera. '
          'Se trabaja en equipo de tres.',
      requisitos: ['Buena condición física'],
    ),
    vacantes[5],
  ];

  static const postulantes = <Postulante>[
    Postulante(
      id: 'u1',
      nombre: 'Carlos Pérez',
      oficio: 'Albañil',
      calificacion: 4.8,
      trabajosHechos: 23,
      vacanteId: 'v1',
    ),
    Postulante(
      id: 'u2',
      nombre: 'Miguel Ángel Torres',
      oficio: 'Ayudante general',
      calificacion: 4.5,
      trabajosHechos: 11,
      vacanteId: 'v1',
    ),
    Postulante(
      id: 'u5',
      nombre: 'Luis Ortega',
      oficio: 'Albañil',
      calificacion: 4.6,
      trabajosHechos: 15,
      vacanteId: 'v1',
      estado: EstadoPostulacion.aceptada,
    ),
    Postulante(
      id: 'u3',
      nombre: 'Rosa Hernández',
      oficio: 'Limpieza',
      calificacion: 4.9,
      trabajosHechos: 40,
      vacanteId: 'e2',
    ),
    Postulante(
      id: 'u4',
      nombre: 'Jorge Ramírez',
      oficio: 'Cargador',
      calificacion: 4.2,
      trabajosHechos: 7,
      vacanteId: 'e3',
    ),
  ];

  static const trabajosEnCurso = <TrabajoEnCurso>[
    TrabajoEnCurso(
      id: 't1',
      vacante: Vacante(
        id: 'e4',
        titulo: 'Reparación de banqueta',
        categoria: 'Albañilería',
        empleador: 'Constructora Ríos',
        zona: 'Centro',
        puestos: 1,
        pago: 500,
        fecha: 'Hoy',
        horario: '8:00 – 16:00',
        descripcion: 'Romper y volver a colar 6 m² de banqueta.',
      ),
      trabajador: 'Pedro Sánchez',
      inicio: 'Inició hoy a las 8:00',
      progreso: 0.6,
    ),
    TrabajoEnCurso(
      id: 't2',
      vacante: Vacante(
        id: 'e5',
        titulo: 'Instalación de tablaroca',
        categoria: 'Albañilería',
        empleador: 'Constructora Ríos',
        zona: 'Barrio Guadalupe',
        puestos: 1,
        pago: 2400,
        periodoPago: 'trabajo',
        fecha: 'Lun 27 – Mié 29 oct',
        horario: '9:00 – 17:00',
        descripcion: 'Muro divisorio de tablaroca de 4 × 2.6 m con acabado.',
      ),
      trabajador: 'Daniel Cruz',
      inicio: 'Día 1 de 3',
      progreso: 0.3,
    ),
  ];

  static const trabajador = (
    nombre: 'Juan Flores Ruiz',
    oficio: 'Albañil y ayudante general',
    telefono: '919 123 4567',
    correo: 'juan.flores@correo.com',
    zona: 'Centro',
    calificacion: 4.7,
    trabajos: 18,
  );

  static const empleador = (
    nombre: 'Constructora Ríos',
    contacto: 'Fernanda Ríos',
    telefono: '919 876 5432',
    correo: 'contacto@constructorarios.mx',
    zona: 'Centro',
  );
}
