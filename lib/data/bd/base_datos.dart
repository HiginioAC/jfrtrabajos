import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../mock.dart';

/// Base de datos local (SQLite) de JFRTrabajos.
///
/// Guarda en el teléfono lo que el usuario necesita aunque no tenga
/// internet: su perfil, el catálogo de vacantes descargado, sus
/// postulaciones, las vacantes que publicó, los avisos leídos y sus
/// preferencias. Todas las consultas usan parámetros (`?`) para evitar
/// inyección SQL.
class BaseDatos {
  BaseDatos._();

  static final instancia = BaseDatos._();

  static const nombreArchivo = 'jfrtrabajos.db';
  static const version = 2;

  /// Tablas que se pueden consultar desde la pantalla de datos locales.
  static const tablas = [
    'perfil',
    'categorias',
    'vacantes',
    'postulaciones',
    'disponibilidad',
    'avisos_leidos',
    'preferencias',
  ];

  Database? _bd;

  Future<Database> get bd async => _bd ??= await _abrir();

  Future<String> ruta() async =>
      p.join(await getDatabasesPath(), nombreArchivo);

  Future<Database> _abrir() async {
    return openDatabase(
      await ruta(),
      version: version,
      onConfigure: (bd) => bd.execute('PRAGMA foreign_keys = ON'),
      onCreate: (bd, version) async {
        final lote = bd.batch();
        for (final sql in esquema) {
          lote.execute(sql);
        }
        await lote.commit(noResult: true);
        await _sembrar(bd);
      },
      // Versión 2: los datos de ejemplo pasaron de la CDMX a Ocosingo.
      // Como solo son datos de prueba, se borran las tablas y se vuelven a
      // crear y sembrar.
      onUpgrade: (bd, anterior, nueva) async {
        final lote = bd.batch();
        for (final tabla in tablas.reversed) {
          lote.execute('DROP TABLE IF EXISTS $tabla');
        }
        for (final sql in esquema) {
          lote.execute(sql);
        }
        await lote.commit(noResult: true);
        await _sembrar(bd);
      },
    );
  }

  /// Sentencias DDL del modelo de datos local.
  static const esquema = <String>[
    '''
    CREATE TABLE perfil (
      id          INTEGER PRIMARY KEY CHECK (id = 1),
      nombre      TEXT    NOT NULL,
      oficio      TEXT    NOT NULL,
      zona        TEXT    NOT NULL,
      celular     TEXT    NOT NULL,
      foto_ruta   TEXT,
      latitud     REAL,
      longitud    REAL,
      actualizado TEXT    NOT NULL
    )''',
    '''
    CREATE TABLE categorias (
      id     INTEGER PRIMARY KEY AUTOINCREMENT,
      nombre TEXT    NOT NULL UNIQUE
    )''',
    '''
    CREATE TABLE vacantes (
      id                 TEXT    PRIMARY KEY,
      titulo             TEXT    NOT NULL,
      categoria_id       INTEGER NOT NULL REFERENCES categorias(id),
      empleador          TEXT    NOT NULL,
      empleador_revisado INTEGER NOT NULL DEFAULT 1,
      zona               TEXT    NOT NULL,
      latitud            REAL,
      longitud           REAL,
      puestos            INTEGER NOT NULL CHECK (puestos > 0),
      pago               INTEGER NOT NULL CHECK (pago > 0),
      periodo_pago       TEXT    NOT NULL DEFAULT 'día',
      descripcion        TEXT    NOT NULL,
      fecha              TEXT    NOT NULL,
      horario            TEXT    NOT NULL,
      requisitos         TEXT    NOT NULL DEFAULT '[]',
      estado             TEXT    NOT NULL DEFAULT 'abierta'
                         CHECK (estado IN ('abierta', 'cerrada')),
      en_catalogo        INTEGER NOT NULL DEFAULT 1,
      propia             INTEGER NOT NULL DEFAULT 0,
      publicada_en       TEXT
    )''',
    '''
    CREATE TABLE postulaciones (
      id                 TEXT PRIMARY KEY,
      vacante_id         TEXT NOT NULL
                         REFERENCES vacantes(id) ON DELETE CASCADE,
      estado             TEXT NOT NULL CHECK (estado IN
                         ('pendiente', 'aceptada', 'rechazada', 'retirada')),
      fecha              TEXT NOT NULL,
      telefono_empleador TEXT NOT NULL,
      creada_en          TEXT NOT NULL
    )''',
    'CREATE INDEX idx_postulaciones_vacante ON postulaciones(vacante_id)',
    '''
    CREATE TABLE disponibilidad (
      dia INTEGER PRIMARY KEY CHECK (dia BETWEEN 0 AND 6)
    )''',
    '''
    CREATE TABLE avisos_leidos (
      aviso_id TEXT PRIMARY KEY,
      leido_en TEXT NOT NULL
    )''',
    '''
    CREATE TABLE preferencias (
      clave TEXT    PRIMARY KEY,
      valor INTEGER NOT NULL CHECK (valor IN (0, 1))
    )''',
  ];

  /// Coordenadas aproximadas de las zonas de los datos de ejemplo (Ocosingo).
  /// Centro: 16.9067, -92.0939. Los barrios se ubicaron con la distancia y
  /// dirección al centro que publica mexico.pueblosamerica.com.
  static const coordenadasZona = <String, (double, double)>{
    'Centro': (16.9067, -92.0939),
    'Barrio Lindavista': (16.9102, -92.0976), // 550 m al noroeste
    'Barrio Guadalupe': (16.9011, -92.0939), // 620 m al sur
    'Barrio Nuevo': (16.9015, -92.0885), // 810 m al sureste
    'Barrio Nuevo México': (16.9003, -92.1005), // 1.0 km al suroeste
    'Barrio Lacantún': (16.9067, -92.0836), // 1.1 km al este
  };

  static const preferenciasIniciales = <String, bool>{
    'vacantes': true,
    'invitaciones': true,
    'postulaciones': true,
    'postulantes': true,
    'trabajos': true,
    'recordatorios': false,
    'sonido': true,
    'vibracion': true,
    'silencio': false,
    'huella': true,
  };

  // ------------------------------------------------------ Datos iniciales

  /// La primera vez se llena con los datos de ejemplo del prototipo.
  /// Cuando exista la API, aquí se guardará lo que se descargue.
  Future<void> _sembrar(Database bd) async {
    final ahora = DateTime.now();
    final lote = bd.batch();

    final categorias = {
      ...Mock.categorias.skip(1),
      ...Mock.vacantes.map((v) => v.categoria),
      ...Mock.vacantesEmpleador.map((v) => v.categoria),
    };
    for (final nombre in categorias) {
      lote.insert('categorias', {'nombre': nombre});
    }
    await lote.commit(noResult: true);

    for (final v in Mock.vacantes) {
      await insertarVacante(v, bd: bd);
    }
    var i = 0;
    for (final v in Mock.vacantesEmpleador) {
      final publicada = ahora.subtract(Duration(hours: i++)).toIso8601String();
      final existe = await bd.update(
        'vacantes',
        {'propia': 1, 'publicada_en': publicada},
        where: 'id = ?',
        whereArgs: [v.id],
      );
      if (existe == 0) {
        await insertarVacante(
          v,
          propia: true,
          enCatalogo: false,
          publicadaEn: publicada,
          bd: bd,
        );
      }
    }

    i = 0;
    for (final postulacion in Mock.postulaciones) {
      await bd.insert('vacantes', {
        ..._aMapa(
          postulacion.vacante,
          await _idCategoria(bd, postulacion.vacante.categoria),
        ),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      await guardarPostulacion(
        postulacion,
        creadaEn: ahora.subtract(Duration(hours: i++)),
        bd: bd,
      );
    }

    await bd.insert('perfil', {
      'id': 1,
      'nombre': Mock.trabajador.nombre,
      'oficio': Mock.trabajador.oficio,
      'zona': Mock.trabajador.zona,
      'celular': Mock.trabajador.telefono,
      'actualizado': ahora.toIso8601String(),
    });

    final resto = bd.batch();
    for (var dia = 0; dia <= 5; dia++) {
      resto.insert('disponibilidad', {'dia': dia});
    }
    for (final a in [...Mock.avisos, ...Mock.avisosEmpleador]) {
      if (a.leido) {
        resto.insert('avisos_leidos', {
          'aviso_id': a.id,
          'leido_en': ahora.toIso8601String(),
        });
      }
    }
    preferenciasIniciales.forEach((clave, valor) {
      resto.insert('preferencias', {'clave': clave, 'valor': valor ? 1 : 0});
    });
    await resto.commit(noResult: true);
  }

  // ------------------------------------------------------------ Vacantes

  Future<int> _idCategoria(DatabaseExecutor bd, String nombre) async {
    final filas = await bd.query(
      'categorias',
      columns: ['id'],
      where: 'nombre = ?',
      whereArgs: [nombre],
      limit: 1,
    );
    if (filas.isNotEmpty) return filas.first['id']! as int;
    return bd.insert('categorias', {'nombre': nombre});
  }

  Map<String, Object?> _aMapa(Vacante v, int categoriaId) {
    final coordenada = coordenadasZona[v.zona];
    return {
      'id': v.id,
      'titulo': v.titulo,
      'categoria_id': categoriaId,
      'empleador': v.empleador,
      'empleador_revisado': v.empleadorRevisado ? 1 : 0,
      'zona': v.zona,
      'latitud': v.latitud ?? coordenada?.$1,
      'longitud': v.longitud ?? coordenada?.$2,
      'puestos': v.puestos,
      'pago': v.pago,
      'periodo_pago': v.periodoPago,
      'descripcion': v.descripcion,
      'fecha': v.fecha,
      'horario': v.horario,
      'requisitos': jsonEncode(v.requisitos),
      'estado': v.estado.name,
    };
  }

  static Vacante _deMapa(Map<String, Object?> f) => Vacante(
    id: f['id']! as String,
    titulo: f['titulo']! as String,
    categoria: f['categoria']! as String,
    empleador: f['empleador']! as String,
    empleadorRevisado: f['empleador_revisado'] == 1,
    zona: f['zona']! as String,
    latitud: f['latitud'] as double?,
    longitud: f['longitud'] as double?,
    puestos: f['puestos']! as int,
    pago: f['pago']! as int,
    periodoPago: f['periodo_pago']! as String,
    descripcion: f['descripcion']! as String,
    fecha: f['fecha']! as String,
    horario: f['horario']! as String,
    requisitos: (jsonDecode(f['requisitos']! as String) as List).cast<String>(),
    estado: EstadoVacante.values.byName(f['estado']! as String),
  );

  Future<void> insertarVacante(
    Vacante v, {
    bool propia = false,
    bool enCatalogo = true,
    String? publicadaEn,
    DatabaseExecutor? bd,
  }) async {
    final ejecutor = bd ?? await this.bd;
    await ejecutor.insert('vacantes', {
      ..._aMapa(v, await _idCategoria(ejecutor, v.categoria)),
      'en_catalogo': enCatalogo ? 1 : 0,
      'propia': propia ? 1 : 0,
      'publicada_en': publicadaEn,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Catálogo de vacantes (`propias: false`) o vacantes que publicó el
  /// empleador (`propias: true`).
  Future<List<Vacante>> vacantes({required bool propias}) async {
    final filas = await (await bd).rawQuery(
      '''
      SELECT v.*, c.nombre AS categoria
      FROM vacantes v
      JOIN categorias c ON c.id = v.categoria_id
      WHERE ${propias ? 'v.propia' : 'v.en_catalogo'} = ?
      ORDER BY ${propias ? 'v.publicada_en DESC' : 'v.rowid'}
      ''',
      [1],
    );
    return filas.map(_deMapa).toList();
  }

  Future<void> cambiarEstadoVacante(String id, EstadoVacante estado) async {
    await (await bd).update(
      'vacantes',
      {'estado': estado.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ------------------------------------------------------- Postulaciones

  Future<List<Postulacion>> postulaciones() async {
    final filas = await (await bd).rawQuery('''
      SELECT p.id AS p_id, p.estado AS p_estado, p.fecha AS p_fecha,
             p.telefono_empleador AS p_telefono,
             v.*, c.nombre AS categoria
      FROM postulaciones p
      JOIN vacantes v ON v.id = p.vacante_id
      JOIN categorias c ON c.id = v.categoria_id
      ORDER BY p.creada_en DESC
      ''');
    return [
      for (final f in filas)
        Postulacion(
          id: f['p_id']! as String,
          vacante: _deMapa(f),
          estado: EstadoPostulacion.values.byName(f['p_estado']! as String),
          fecha: f['p_fecha']! as String,
          telefonoEmpleador: f['p_telefono']! as String,
        ),
    ];
  }

  /// Inserta una postulación nueva o actualiza su estado si ya existe.
  Future<void> guardarPostulacion(
    Postulacion postulacion, {
    DateTime? creadaEn,
    DatabaseExecutor? bd,
  }) async {
    final ejecutor = bd ?? await this.bd;
    final cambiadas = await ejecutor.update(
      'postulaciones',
      {'estado': postulacion.estado.name},
      where: 'id = ?',
      whereArgs: [postulacion.id],
    );
    if (cambiadas > 0) return;
    await ejecutor.insert('postulaciones', {
      'id': postulacion.id,
      'vacante_id': postulacion.vacante.id,
      'estado': postulacion.estado.name,
      'fecha': postulacion.fecha,
      'telefono_empleador': postulacion.telefonoEmpleador,
      'creada_en': (creadaEn ?? DateTime.now()).toIso8601String(),
    });
  }

  // -------------------------------------------------------------- Perfil

  Future<Map<String, Object?>?> perfil() async {
    final filas = await (await bd).query('perfil', where: 'id = 1');
    return filas.isEmpty ? null : filas.first;
  }

  Future<void> actualizarPerfil(Map<String, Object?> cambios) async {
    await (await bd).update('perfil', {
      ...cambios,
      'actualizado': DateTime.now().toIso8601String(),
    }, where: 'id = 1');
  }

  Future<Set<int>> disponibilidad() async {
    final filas = await (await bd).query('disponibilidad');
    return {for (final f in filas) f['dia']! as int};
  }

  Future<void> guardarDisponibilidad(Set<int> dias) async {
    await (await bd).transaction((t) async {
      await t.delete('disponibilidad');
      for (final dia in dias) {
        await t.insert('disponibilidad', {'dia': dia});
      }
    });
  }

  // ------------------------------------------------ Avisos y preferencias

  Future<Set<String>> avisosLeidos() async {
    final filas = await (await bd).query('avisos_leidos');
    return {for (final f in filas) f['aviso_id']! as String};
  }

  Future<void> marcarAvisosLeidos(Iterable<String> ids) async {
    final lote = (await bd).batch();
    for (final id in ids) {
      lote.insert('avisos_leidos', {
        'aviso_id': id,
        'leido_en': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await lote.commit(noResult: true);
  }

  Future<Map<String, bool>> preferencias() async {
    final filas = await (await bd).query('preferencias');
    return {for (final f in filas) f['clave']! as String: f['valor'] == 1};
  }

  Future<void> guardarPreferencia(String clave, bool valor) async {
    await (await bd).insert('preferencias', {
      'clave': clave,
      'valor': valor ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ------------------------------------------- Consulta de datos locales

  Future<Map<String, int>> conteos() async {
    final base = await bd;
    return {
      for (final t in tablas)
        t:
            Sqflite.firstIntValue(
              await base.rawQuery('SELECT COUNT(*) FROM $t'),
            ) ??
            0,
    };
  }

  /// Primeras filas de una tabla. Solo acepta nombres de [tablas].
  Future<List<Map<String, Object?>>> filas(String tabla, {int limite = 20}) {
    if (!tablas.contains(tabla)) {
      throw ArgumentError.value(tabla, 'tabla', 'Tabla no permitida');
    }
    return bd.then((b) => b.query(tabla, limit: limite));
  }
}
