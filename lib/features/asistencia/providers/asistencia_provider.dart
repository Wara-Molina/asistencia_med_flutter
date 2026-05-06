// lib/features/asistencia/providers/asistencia_provider.dart

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/device_info_service.dart';
import '../../../core/services/offline_db_service.dart';
import '../../../core/services/storage_service.dart';

import '../models/clase_model.dart';
import '../models/sesion_model.dart';

// ─────────────────────────────────────────────
// ESTADOS
// ─────────────────────────────────────────────

enum AsistenciaEstado {

  idle,

  cargando,

  sesionActiva,

  exito,

  error,
}

// ─────────────────────────────────────────────
// STATE
// ─────────────────────────────────────────────

class AsistenciaState {

  final AsistenciaEstado estado;

  final String? mensaje;

  final int? sesionId;

  final bool tieneSesionActiva;

  final List<ClaseModel> clasesHoy;

  final SesionModel? sesion;

  final DateTime? ultimoHeartbeat;

  final int pendientesOffline;

  const AsistenciaState({

    this.estado = AsistenciaEstado.idle,

    this.mensaje,

    this.sesionId,

    this.tieneSesionActiva = false,

    this.clasesHoy = const [],

    this.sesion,

    this.ultimoHeartbeat,

    this.pendientesOffline = 0,
  });

  AsistenciaState copyWith({

    AsistenciaEstado? estado,

    String? mensaje,

    int? sesionId,

    bool? tieneSesionActiva,

    List<ClaseModel>? clasesHoy,

    SesionModel? sesion,

    DateTime? ultimoHeartbeat,

    int? pendientesOffline,

  }) {

    return AsistenciaState(

      estado:
          estado ?? this.estado,

      mensaje:
          mensaje,

      sesionId:
          sesionId ?? this.sesionId,

      tieneSesionActiva:
          tieneSesionActiva
              ?? this.tieneSesionActiva,

      clasesHoy:
          clasesHoy ?? this.clasesHoy,

      sesion:
          sesion ?? this.sesion,

      ultimoHeartbeat:
          ultimoHeartbeat
              ?? this.ultimoHeartbeat,

      pendientesOffline:
          pendientesOffline
              ?? this.pendientesOffline,
    );
  }
}

// ─────────────────────────────────────────────
// NOTIFIER
// ─────────────────────────────────────────────

class AsistenciaNotifier
    extends StateNotifier<AsistenciaState> {

  AsistenciaNotifier()
      : super(const AsistenciaState()) {

    _restaurarSesion();
  }

  Timer? _heartbeatTimer;

  // ───────────────────────────────────────────
  // RESTAURAR SESIÓN
  // ───────────────────────────────────────────

  Future<void> _restaurarSesion() async {

    final sesionId =
        await StorageService
            .getSesionActiva();

    if (sesionId == null) return;

    state = state.copyWith(

      sesionId: sesionId,

      tieneSesionActiva: true,

      estado: AsistenciaEstado.sesionActiva,
    );
  }

  // ───────────────────────────────────────────
  // CARGAR CLASES
  // ───────────────────────────────────────────

  Future<void> cargarClasesHoy() async {

    state = state.copyWith(
      estado: AsistenciaEstado.cargando,
    );

    try {

      final res = await ApiService.get(
        ApiConstants.clasesHoy,
      );

      final clases =
          (res.data['clases'] as List)
              .map((j) =>
                  ClaseModel.fromJson(j))
              .toList();

      // Estado sesión
      final estadoRes =
          await ApiService.get(
            ApiConstants.asistenciaEstado,
          );

      final activa =
          estadoRes.data['activo']
              == true;

      final sesionId =
          estadoRes.data['sesion_id'];

      if (activa && sesionId != null) {

        await StorageService
            .saveSesionActiva(
              sesionId,
            );
      }

      state = state.copyWith(

        estado: AsistenciaEstado.idle,

        clasesHoy: clases,

        tieneSesionActiva: activa,

        sesionId: sesionId,
      );

    } catch (_) {

      state = state.copyWith(

        estado: AsistenciaEstado.error,

        mensaje:
            'No se pudieron cargar las clases',
      );
    }
  }

  // ───────────────────────────────────────────
  // ENTRADA
  // ───────────────────────────────────────────

  Future<bool> marcarEntrada({

    required int claseId,

    required double lat,

    required double lng,

    required double accuracy,

  }) async {

    state = state.copyWith(
      estado: AsistenciaEstado.cargando,
    );

    try {

      final deviceInfo =
          await DeviceInfoService
              .getDeviceInfo();

      final res = await ApiService.post(

        ApiConstants.asistenciaEntrada,

        {

          'clase_id': claseId,

          'lat': lat,

          'lng': lng,

          'accuracy': accuracy,

          'es_mock':
              false,

          'es_root':
              deviceInfo.esRoot,

          'es_emulador':
              deviceInfo.esEmulador,

          'bateria_porcentaje':
              deviceInfo.bateria,
        },
      );

      final sesionId =
          res.data['sesion_id'];

      await StorageService
          .saveSesionActiva(
            sesionId,
          );

      state = state.copyWith(

        estado:
            AsistenciaEstado.sesionActiva,

        sesionId: sesionId,

        tieneSesionActiva: true,

        mensaje:
            'Entrada registrada correctamente',
      );

      _iniciarHeartbeats();

      return true;

    } on DioException catch (e) {

      state = state.copyWith(

        estado:
            AsistenciaEstado.error,

        mensaje:
            e.response?.data['error']
            ?? 'Error al marcar entrada',
      );

      return false;
    }
  }

  // ───────────────────────────────────────────
  // SALIDA
  // ───────────────────────────────────────────

  Future<bool> marcarSalida({

    required double lat,

    required double lng,

    required double accuracy,

  }) async {

    state = state.copyWith(
      estado: AsistenciaEstado.cargando,
    );

    try {

      final res = await ApiService.post(

        ApiConstants.asistenciaSalida,

        {

          'lat': lat,

          'lng': lng,

          'accuracy': accuracy,
        },
      );

      _heartbeatTimer?.cancel();

      await StorageService
          .deleteSesionActiva();

      final resultado =
          res.data['resultado'];

      state = state.copyWith(

        estado:
            AsistenciaEstado.exito,

        tieneSesionActiva: false,

        sesionId: null,

        mensaje:
            resultado == 'aprobada'
                ? 'Asistencia aprobada'
                : 'Sesión finalizada: $resultado',
      );

      return true;

    } on DioException catch (e) {

      state = state.copyWith(

        estado:
            AsistenciaEstado.error,

        mensaje:
            e.response?.data['error']
            ?? 'Error al marcar salida',
      );

      return false;
    }
  }

  // ───────────────────────────────────────────
  // HEARTBEAT
  // ───────────────────────────────────────────

  Future<void> enviarHeartbeat({

    required double lat,

    required double lng,

    required double accuracy,

  }) async {

    if (state.sesionId == null) return;

    final ahora = DateFormat(
      'yyyy-MM-dd HH:mm:ss',
    ).format(DateTime.now());

    final conectado =
        await _tieneInternet();

    final deviceInfo =
        await DeviceInfoService
            .getDeviceInfo();

    final payload = {

      'lat': lat,

      'lng': lng,

      'accuracy': accuracy,

      'registrado_en': ahora,

      'es_mock': false,

      'es_root':
          deviceInfo.esRoot,

      'es_emulador':
          deviceInfo.esEmulador,

      'gps_activado': true,

      'internet_activo':
          conectado,

      'bateria_porcentaje':
          deviceInfo.bateria,
    };

    // ─────────────────────────────────────────
    // ONLINE
    // ─────────────────────────────────────────

    if (conectado) {

      try {

        await ApiService.post(
          ApiConstants.asistenciaHeartbeat,
          payload,
        );

        state = state.copyWith(
          ultimoHeartbeat:
              DateTime.now(),
        );

        await _sincronizarOffline();

        return;

      } catch (_) {}
    }

    // ─────────────────────────────────────────
    // OFFLINE
    // ─────────────────────────────────────────

    await OfflineDbService
        .guardarHeartbeat(

      sesionId:
          state.sesionId!,

      lat: lat,

      lng: lng,

      accuracy: accuracy,

      tipo: 'heartbeat',

      registradoEn: ahora,

      esMock: false,

      esRoot:
          deviceInfo.esRoot,

      esEmulador:
          deviceInfo.esEmulador,

      gpsActivado: true,

      internetActivo: conectado,

      bateriaPorcentaje:
          deviceInfo.bateria,
    );

    final pendientes =
        await OfflineDbService
            .contarPendientes(
              state.sesionId!,
            );

    state = state.copyWith(
      pendientesOffline:
          pendientes,
    );
  }

  // ───────────────────────────────────────────
  // SINCRONIZAR OFFLINE
  // ───────────────────────────────────────────

  Future<void> _sincronizarOffline() async {

    if (state.sesionId == null) return;

    final pendientes =
        await OfflineDbService
            .getPendientesPorSesion(
              state.sesionId!,
            );

    if (pendientes.isEmpty) return;

    try {

      await ApiService.post(

        ApiConstants.offlineSincronizar,

        {

          'sesion_id':
              state.sesionId,

          'registros':
              pendientes.map((r) {

            return {

              'lat':
                  r['lat'],

              'lng':
                  r['lng'],

              'accuracy':
                  r['accuracy'],

              'tipo':
                  r['tipo'],

              'registrado_en':
                  r['registrado_en'],

              'es_mock':
                  r['es_mock'] == 1,

              'es_root':
                  r['es_root'] == 1,

              'es_emulador':
                  r['es_emulador'] == 1,

              'gps_activado':
                  r['gps_activado'] == 1,

              'internet_activo':
                  r['internet_activo'] == 1,

              'bateria_porcentaje':
                  r['bateria_porcentaje'],
            };

          }).toList(),
        },
      );

      await OfflineDbService
          .marcarSincronizados(
            state.sesionId!,
          );

      final total =
          await OfflineDbService
              .contarPendientes(
                state.sesionId!,
              );

      state = state.copyWith(
        pendientesOffline: total,
      );

    } catch (_) {}
  }

  // ───────────────────────────────────────────
  // TIMER HEARTBEATS
  // ───────────────────────────────────────────

  void _iniciarHeartbeats() {

    _heartbeatTimer?.cancel();

    _heartbeatTimer = Timer.periodic(

      const Duration(

        seconds:
            ApiConstants
                .heartbeatIntervalSeconds,
      ),

      (_) {

        // El envío real se hace
        // desde el GPS provider
      },
    );
  }

  // ───────────────────────────────────────────
  // INTERNET
  // ───────────────────────────────────────────

  Future<bool>
      _tieneInternet() async {

    final result =
        await Connectivity()
            .checkConnectivity();

    return result
        != ConnectivityResult.none;
  }

  // ───────────────────────────────────────────
  // RESET
  // ───────────────────────────────────────────

  void resetMensaje() {

    state = state.copyWith(

      mensaje: null,

      estado: AsistenciaEstado.idle,
    );
  }

  @override
  void dispose() {

    _heartbeatTimer?.cancel();

    super.dispose();
  }
}

// ─────────────────────────────────────────────
// PROVIDER
// ─────────────────────────────────────────────

final asistenciaProvider =
    StateNotifierProvider<
      AsistenciaNotifier,
      AsistenciaState
    >((ref) {

  return AsistenciaNotifier();
});