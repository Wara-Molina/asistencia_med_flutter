// lib/core/constants/api_constants.dart

import 'package:flutter/foundation.dart'; // ✅ necesario para kIsWeb

class ApiConstants {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000/api';
    }
    return 'http://192.168.1.214:8000/api'; // ✅ tu IP real
  }

  static const String login               = '/login';
  static const String logout              = '/logout';
  static const String dispositivo         = '/dispositivo';
  static const String clasesHoy           = '/clases/hoy';
  static const String clases              = '/clases';
  static const String asistenciaEstado    = '/asistencia/estado';
  static const String asistenciaEntrada   = '/asistencia/entrada';
  static const String asistenciaHeartbeat = '/asistencia/heartbeat';
  static const String asistenciaSalida    = '/asistencia/salida';
  static const String historial           = '/reportes/historial';
  static const String resumen             = '/reportes/resumen';
  static const String offlineSesiones     = '/offline/sesiones';
  static const String offlineSincronizar  = '/offline/sincronizar';

  static const String headerDeviceId      = 'X-Device-ID';
  static const String headerDeviceModelo  = 'X-Device-Modelo';
  static const String headerDeviceAndroid = 'X-Device-Android';
  static const String headerDeviceApp     = 'X-Device-AppVersion';
}