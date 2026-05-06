import 'dart:async';

import 'package:flutter_background_service/flutter_background_service.dart';

import 'package:flutter_background_service_android/flutter_background_service_android.dart';

import 'package:geolocator/geolocator.dart';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../../features/asistencia/providers/asistencia_provider.dart';

import 'offline_db_service.dart';
import '../../features/asistencia/services/asistencia_api.dart';

class BackgroundService {

  static final FlutterBackgroundService
      _service =
          FlutterBackgroundService();

  // ─────────────────────────────────────────
  // INIT
  // ─────────────────────────────────────────

  static Future<void> initialize()
  async {

    await _service.configure(

      androidConfiguration:
          AndroidConfiguration(

        onStart: onStart,

        autoStart: false,

        isForegroundMode: true,

        autoStartOnBoot: true,

        foregroundServiceTypes: [

          AndroidForegroundType.location,
        ],

        notificationChannelId:
            'asistencia_channel',

        initialNotificationTitle:
            'AsistenciaMed',

        initialNotificationContent:
            'Monitoreando asistencia...',
      ),

      iosConfiguration:
          IosConfiguration(),
    );
  }

  // ─────────────────────────────────────────
  // START
  // ─────────────────────────────────────────

  static Future<void> start()
  async {

    final running =
        await _service.isRunning();

    if (!running) {

      await _service.startService();
    }
  }

  // ─────────────────────────────────────────
  // STOP
  // ─────────────────────────────────────────

  static Future<void> stop()
  async {

    _service.invoke('stop');
  }

  // ─────────────────────────────────────────
  // ON START
  // ─────────────────────────────────────────

  @pragma('vm:entry-point')

  static void onStart(
    ServiceInstance service,
  ) async {

    // ───────────────────────────────────────
    // FOREGROUND
    // ───────────────────────────────────────

    if (
        service
            is AndroidServiceInstance
    ) {

      service.setAsForegroundService();

      service.setForegroundNotificationInfo(

        title: 'AsistenciaMed',

        content:
            'Monitoreando ubicación...',
      );
    }

    // ───────────────────────────────────────
    // STOP EVENT
    // ───────────────────────────────────────

    service.on('stop').listen((_) {

      service.stopSelf();
    });

    // ───────────────────────────────────────
    // GPS STREAM
    // ───────────────────────────────────────

    final locationSettings =
        const LocationSettings(

      accuracy:
          LocationAccuracy.high,

      distanceFilter: 5,
    );

    StreamSubscription<Position>?
        positionSub;

    positionSub =
        Geolocator.getPositionStream(

      locationSettings:
          locationSettings,

    ).listen(

      (position) async {

        try {

          // ─────────────────────────────────
          // CONNECTIVITY
          // ─────────────────────────────────

          final connectivity =
              await Connectivity()
                  .checkConnectivity();

          final online =
              connectivity !=
              ConnectivityResult.none;

          // ─────────────────────────────────
          // PAYLOAD
          // ─────────────────────────────────

final data = {

  'sesion_id': 1,

  'lat': position.latitude,

  'lng': position.longitude,

  'accuracy': position.accuracy,

  'tipo': 'heartbeat',

  'registrado_en':
      DateTime.now().toIso8601String(),

  'internet_activo':
      online ? 1 : 0,

  'sincronizado': 0,
};
          

          // ─────────────────────────────────
          // OFFLINE SAVE
          // ─────────────────────────────────

          if (!online) {

            await OfflineDbService.guardarHeartbeatSimple(
  data,
);

            return;
          }

          // ─────────────────────────────────
          // SEND TO SERVER
          // ─────────────────────────────────

          await AsistenciaApi
              .heartbeat(
            data,
          );

          // ─────────────────────────────────
          // SYNC OFFLINE
          // ─────────────────────────────────

          await OfflineDbService
              .sincronizarPendientes();

        } catch (_) {}
      },
    );

    // ───────────────────────────────────────
    // SAFETY TIMER
    // ───────────────────────────────────────

    Timer.periodic(

      const Duration(seconds: 60),

      (_) async {

        final enabled =
            await Geolocator
                .isLocationServiceEnabled();

        if (!enabled) {

          if (
              service
                  is AndroidServiceInstance
          ) {

            service
                .setForegroundNotificationInfo(

              title:
                  'GPS desactivado',

              content:
                  'Activa ubicación',
            );
          }
        }
      },
    );

    // ───────────────────────────────────────
    // DESTROY
    // ───────────────────────────────────────

    service.on('stop').listen((_) async {

      await positionSub?.cancel();

      service.stopSelf();
    });
  }
}