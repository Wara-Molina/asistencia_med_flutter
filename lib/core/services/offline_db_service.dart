// lib/core/services/offline_db_service.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class OfflineDbService {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'asistencia_offline.db');
    return openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute('''
        CREATE TABLE heartbeats_pendientes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          sesion_id INTEGER NOT NULL,
          lat REAL NOT NULL,
          lng REAL NOT NULL,
          accuracy REAL NOT NULL,
          tipo TEXT NOT NULL DEFAULT 'heartbeat',
          registrado_en TEXT NOT NULL,
          sincronizado INTEGER NOT NULL DEFAULT 0
        )
      ''');
    });
  }

  // Guardar heartbeat cuando no hay internet
  static Future<void> guardarHeartbeat({
    required int sesionId,
    required double lat,
    required double lng,
    required double accuracy,
    required String tipo,
    required String registradoEn,
  }) async {
    final database = await db;
    await database.insert('heartbeats_pendientes', {
      'sesion_id': sesionId,
      'lat': lat,
      'lng': lng,
      'accuracy': accuracy,
      'tipo': tipo,
      'registrado_en': registradoEn,
      'sincronizado': 0,
    });
  }

  // Obtener pendientes por sesión
  static Future<List<Map<String, dynamic>>> getPendientesPorSesion(int sesionId) async {
    final database = await db;
    return database.query(
      'heartbeats_pendientes',
      where: 'sesion_id = ? AND sincronizado = 0',
      whereArgs: [sesionId],
      orderBy: 'registrado_en ASC',
    );
  }

  // Marcar como sincronizados
  static Future<void> marcarSincronizados(int sesionId) async {
    final database = await db;
    await database.update(
      'heartbeats_pendientes',
      {'sincronizado': 1},
      where: 'sesion_id = ? AND sincronizado = 0',
      whereArgs: [sesionId],
    );
  }

  static Future<int> contarPendientes(int sesionId) async {
    final database = await db;
    final result = await database.rawQuery(
      'SELECT COUNT(*) as c FROM heartbeats_pendientes WHERE sesion_id = ? AND sincronizado = 0',
      [sesionId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}