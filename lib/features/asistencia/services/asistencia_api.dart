import '../../../core/services/api_service.dart';

class AsistenciaApi {

  // ───────────────────────────────────────
  // HEARTBEAT
  // ───────────────────────────────────────

  static Future<void> heartbeat(

    Map<String, dynamic> data,

  ) async {

    await ApiService.post(

      '/asistencia/heartbeat',

      data,
    );
  }
}