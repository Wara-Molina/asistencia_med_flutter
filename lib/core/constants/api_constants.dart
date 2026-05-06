// lib/core/constants/api_constants.dart

import 'package:flutter/foundation.dart';

class ApiConstants {

  /// URL base API Laravel
  static String get baseUrl {

    // Web
    if (kIsWeb) {
      return 'http://localhost:8000/api/v1';
    }

    // Android físico
    return 'http://192.168.0.133:8000/api/v1';
  }

  // ─────────────────────────────────────────────
  // GENERAL
  // ─────────────────────────────────────────────

  static const String health = '/health';

  // ─────────────────────────────────────────────
  // AUTH
  // ─────────────────────────────────────────────

  static const String login  = '/login';
  static const String logout = '/logout';

  // ─────────────────────────────────────────────
  // DISPOSITIVO
  // ─────────────────────────────────────────────

  static const String dispositivo = '/dispositivo';

  // ─────────────────────────────────────────────
  // CLASES
  // ─────────────────────────────────────────────

  static const String clasesHoy = '/clases/hoy';
  static const String clases    = '/clases';

  // ─────────────────────────────────────────────
  // ASISTENCIA
  // ─────────────────────────────────────────────

  static const String asistenciaEstado    = '/asistencia/estado';

  static const String asistenciaEntrada   = '/asistencia/entrada';

  static const String asistenciaHeartbeat = '/asistencia/heartbeat';

  static const String asistenciaSalida    = '/asistencia/salida';

  // ─────────────────────────────────────────────
  // REPORTES
  // ─────────────────────────────────────────────

  static const String historial = '/reportes/historial';

  static const String resumen   = '/reportes/resumen';

  // ─────────────────────────────────────────────
  // OFFLINE
  // ─────────────────────────────────────────────

  static const String offlineSesiones    = '/offline/sesiones';

  static const String offlineSincronizar = '/offline/sincronizar';

  // ─────────────────────────────────────────────
  // HEADERS PERSONALIZADOS
  // ─────────────────────────────────────────────

  static const String headerDeviceId =
      'X-Device-ID';

  static const String headerDeviceModelo =
      'X-Device-Modelo';

  static const String headerDeviceAndroid =
      'X-Device-Android';

  static const String headerDeviceApp =
      'X-Device-AppVersion';

  static const String headerDeviceBrand =
      'X-Device-Brand';

  static const String headerBattery =
      'X-Battery-Level';

  static const String headerRoot =
      'X-Device-Root';

  static const String headerEmulator =
      'X-Device-Emulator';

  // ─────────────────────────────────────────────
  // TIMEOUTS
  // ─────────────────────────────────────────────

  static const int connectTimeoutSeconds = 10;

  static const int receiveTimeoutSeconds = 15;

  // ─────────────────────────────────────────────
  // GPS
  // ─────────────────────────────────────────────

  static const int heartbeatIntervalSeconds = 60;

  static const double maxGpsAccuracyMeters = 20;

  // ─────────────────────────────────────────────
  // STORAGE KEYS
  // ─────────────────────────────────────────────

  static const String storageToken =
      'auth_token';

  static const String storageDeviceId =
      'device_id';

  static const String storageUser =
      'user_data';

  static const String storageSesionActiva =
      'sesion_activa';
}