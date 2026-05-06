// lib/core/services/offline_db_service.dart

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class OfflineDbService {

  static Database? _db;

  // ─────────────────────────────────────────────
  // DATABASE
  // ─────────────────────────────────────────────

  static Future<Database> get db async {

    _db ??= await _initDb();

    return _db!;
  }

  // ─────────────────────────────────────────────
  // INIT DB
  // ─────────────────────────────────────────────

  static Future<Database> _initDb() async {

    final path = join(
      await getDatabasesPath(),
      'asistencia_offline.db',
    );

    return openDatabase(

      path,

      version: 2,

      onCreate: (db, version) async {

        await db.execute('''

          CREATE TABLE heartbeats_pendientes (

            id INTEGER PRIMARY KEY AUTOINCREMENT,

            sesion_id INTEGER NOT NULL,

            lat REAL NOT NULL,
            lng REAL NOT NULL,

            accuracy REAL NOT NULL,

            tipo TEXT NOT NULL DEFAULT 'heartbeat',

            es_mock INTEGER DEFAULT 0,
            es_root INTEGER DEFAULT 0,
            es_emulador INTEGER DEFAULT 0,

            gps_activado INTEGER DEFAULT 1,
            internet_activo INTEGER DEFAULT 1,

            bateria_porcentaje INTEGER,

            registrado_en TEXT NOT NULL,

            sincronizado INTEGER NOT NULL DEFAULT 0
          )

        ''');
      },

      // ─────────────────────────────────────────
      // MIGRACIONES
      // ─────────────────────────────────────────

      onUpgrade: (
        db,
        oldVersion,
        newVersion,
      ) async {

        if (oldVersion < 2) {

          await db.execute('''
            ALTER TABLE heartbeats_pendientes
            ADD COLUMN es_mock INTEGER DEFAULT 0
          ''');

          await db.execute('''
            ALTER TABLE heartbeats_pendientes
            ADD COLUMN es_root INTEGER DEFAULT 0
          ''');

          await db.execute('''
            ALTER TABLE heartbeats_pendientes
            ADD COLUMN es_emulador INTEGER DEFAULT 0
          ''');

          await db.execute('''
            ALTER TABLE heartbeats_pendientes
            ADD COLUMN gps_activado INTEGER DEFAULT 1
          ''');

          await db.execute('''
            ALTER TABLE heartbeats_pendientes
            ADD COLUMN internet_activo INTEGER DEFAULT 1
          ''');

          await db.execute('''
            ALTER TABLE heartbeats_pendientes
            ADD COLUMN bateria_porcentaje INTEGER
          ''');
        }
      },
    );
  }

  // ─────────────────────────────────────────────
  // GUARDAR HEARTBEAT
  // ─────────────────────────────────────────────

  static Future<void> guardarHeartbeat({

    required int sesionId,

    required double lat,
    required double lng,

    required double accuracy,

    required String tipo,

    required String registradoEn,

    bool esMock = false,
    bool esRoot = false,
    bool esEmulador = false,

    bool gpsActivado = true,
    bool internetActivo = true,

    int? bateriaPorcentaje,

  }) async {

    final database = await db;

    await database.insert(

      'heartbeats_pendientes',

      {

        'sesion_id': sesionId,

        'lat': lat,
        'lng': lng,

        'accuracy': accuracy,

        'tipo': tipo,

        'es_mock': esMock ? 1 : 0,
        'es_root': esRoot ? 1 : 0,
        'es_emulador': esEmulador ? 1 : 0,

        'gps_activado': gpsActivado ? 1 : 0,
        'internet_activo': internetActivo ? 1 : 0,

        'bateria_porcentaje': bateriaPorcentaje,

        'registrado_en': registradoEn,

        'sincronizado': 0,
      },
    );
  }

  // ─────────────────────────────────────────────
  // OBTENER PENDIENTES POR SESIÓN
  // ─────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>>
      getPendientesPorSesion(
        int sesionId,
      ) async {

    final database = await db;

    return database.query(

      'heartbeats_pendientes',

      where:
          'sesion_id = ? AND sincronizado = 0',

      whereArgs: [sesionId],

      orderBy: 'registrado_en ASC',
    );
  }

  // ─────────────────────────────────────────────
  // MARCAR SINCRONIZADOS
  // ─────────────────────────────────────────────

  static Future<void> marcarSincronizados(
    int sesionId,
  ) async {

    final database = await db;

    await database.update(

      'heartbeats_pendientes',

      {
        'sincronizado': 1,
      },

      where:
          'sesion_id = ? AND sincronizado = 0',

      whereArgs: [sesionId],
    );
  }

  // ─────────────────────────────────────────────
  // CONTAR PENDIENTES SESIÓN
  // ─────────────────────────────────────────────

  static Future<int> contarPendientes(
    int sesionId,
  ) async {

    final database = await db;

    final result = await database.rawQuery(

      '''
      SELECT COUNT(*) as c
      FROM heartbeats_pendientes
      WHERE sesion_id = ?
      AND sincronizado = 0
      ''',

      [sesionId],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ─────────────────────────────────────────────
  // CONTAR TODOS LOS PENDIENTES
  // ─────────────────────────────────────────────

  static Future<int>
      contarTodosPendientes() async {

    final database = await db;

    final result = await database.rawQuery(

      '''
      SELECT COUNT(*) as c
      FROM heartbeats_pendientes
      WHERE sincronizado = 0
      '''
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ─────────────────────────────────────────────
  // ELIMINAR SINCRONIZADOS
  // ─────────────────────────────────────────────

  static Future<void>
      eliminarSincronizados() async {

    final database = await db;

    await database.delete(

      'heartbeats_pendientes',

      where: 'sincronizado = 1',
    );
  }

  // ─────────────────────────────────────────────
  // LIMPIAR TODO
  // ─────────────────────────────────────────────

  static Future<void> clear() async {

    final database = await db;

    await database.delete(
      'heartbeats_pendientes',
    );
  }

  // ─────────────────────────────────────────────
  // CERRAR DB
  // ─────────────────────────────────────────────

  static Future<void> close() async {

    final database = await db;

    await database.close();

    _db = null;
  }

  // ─────────────────────────────────────────
// GUARDAR SIMPLE
// ─────────────────────────────────────────

static Future<void>
    guardarHeartbeatSimple(

  Map<String, dynamic> data,

) async {

  final database = await db;

  await database.insert(

    'heartbeats_pendientes',

    data,
  );
}

// ─────────────────────────────────────────
// SINCRONIZAR
// ─────────────────────────────────────────

static Future<void>
    sincronizarPendientes() async {

  // luego haremos sync real
}
}