// lib/features/asistencia/providers/asistencia_provider.dart

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/offline_db_service.dart';
import '../models/clase_model.dart';

enum AsistenciaEstado { idle, cargando, sesionActiva, exito, error }

class AsistenciaState {
  final AsistenciaEstado estado;
  final String? mensaje;
  final int? sesionId;
  final bool tieneSesionActiva;
  final List<ClaseModel> clasesHoy;

  const AsistenciaState({
    this.estado = AsistenciaEstado.idle,
    this.mensaje,
    this.sesionId,
    this.tieneSesionActiva = false,
    this.clasesHoy = const [],
  });

  AsistenciaState copyWith({
    AsistenciaEstado? estado,
    String? mensaje,
    int? sesionId,
    bool? tieneSesionActiva,
    List<ClaseModel>? clasesHoy,
  }) => AsistenciaState(
    estado: estado ?? this.estado,
    mensaje: mensaje ?? this.mensaje,
    sesionId: sesionId ?? this.sesionId,
    tieneSesionActiva: tieneSesionActiva ?? this.tieneSesionActiva,
    clasesHoy: clasesHoy ?? this.clasesHoy,
  );
}

class AsistenciaNotifier extends StateNotifier<AsistenciaState> {
  AsistenciaNotifier() : super(const AsistenciaState());

  Future<void> cargarClasesHoy() async {
    state = state.copyWith(estado: AsistenciaEstado.cargando);
    try {
      final res = await ApiService.get(ApiConstants.clasesHoy);
      final clases = (res.data['clases'] as List)
          .map((j) => ClaseModel.fromJson(j))
          .toList();

      // Verificar si hay sesión activa
      final estadoRes = await ApiService.get(ApiConstants.asistenciaEstado);
      final activa = estadoRes.data['activo'] == true;
      final sesionId = estadoRes.data['sesion_id'];

      state = state.copyWith(
        estado: AsistenciaEstado.idle,
        clasesHoy: clases,
        tieneSesionActiva: activa,
        sesionId: sesionId,
      );
    } catch (_) {
      state = state.copyWith(
        estado: AsistenciaEstado.error,
        mensaje: 'No se pudieron cargar las clases',
      );
    }
  }

  Future<bool> marcarEntrada({
    required int claseId,
    required double lat,
    required double lng,
    required double accuracy,
  }) async {
    state = state.copyWith(estado: AsistenciaEstado.cargando);
    try {
      final res = await ApiService.post(ApiConstants.asistenciaEntrada, {
        'clase_id': claseId,
        'lat': lat,
        'lng': lng,
        'accuracy': accuracy,
      });
      final sesionId = res.data['sesion_id'];
      state = state.copyWith(
        estado: AsistenciaEstado.sesionActiva,
        sesionId: sesionId,
        tieneSesionActiva: true,
        mensaje: 'Entrada registrada correctamente',
      );
      // Iniciar heartbeats automáticos
      _iniciarHeartbeats(sesionId, lat, lng, accuracy);
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        estado: AsistenciaEstado.error,
        mensaje: e.response?.data['error'] ?? 'Error al marcar entrada',
      );
      return false;
    }
  }

  Future<bool> marcarSalida({
    required double lat,
    required double lng,
    required double accuracy,
  }) async {
    state = state.copyWith(estado: AsistenciaEstado.cargando);
    try {
      final res = await ApiService.post(ApiConstants.asistenciaSalida, {
        'lat': lat,
        'lng': lng,
        'accuracy': accuracy,
      });
      final resultado = res.data['resultado'];
      state = state.copyWith(
        estado: AsistenciaEstado.exito,
        tieneSesionActiva: false,
        sesionId: null,
        mensaje: resultado == 'aprobada'
            ? 'Asistencia registrada exitosamente'
            : 'Sesión finalizada: $resultado',
      );
      return true;
    } on DioException catch (e) {
      state = state.copyWith(
        estado: AsistenciaEstado.error,
        mensaje: e.response?.data['error'] ?? 'Error al marcar salida',
      );
      return false;
    }
  }

  Future<void> enviarHeartbeat({
    required double lat,
    required double lng,
    required double accuracy,
  }) async {
    if (state.sesionId == null) return;

    final ahora = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    final conectado = await _tieneInternet();

    if (conectado) {
      try {
        await ApiService.post(ApiConstants.asistenciaHeartbeat, {
          'lat': lat, 'lng': lng, 'accuracy': accuracy, 'registrado_en': ahora,
        });
        // Intentar sincronizar offline pendientes
        await _sincronizarOffline();
      } catch (_) {
        // Si falla, guardar offline
        await OfflineDbService.guardarHeartbeat(
          sesionId: state.sesionId!,
          lat: lat, lng: lng, accuracy: accuracy,
          tipo: 'heartbeat', registradoEn: ahora,
        );
      }
    } else {
      await OfflineDbService.guardarHeartbeat(
        sesionId: state.sesionId!,
        lat: lat, lng: lng, accuracy: accuracy,
        tipo: 'heartbeat', registradoEn: ahora,
      );
    }
  }

  Future<void> _sincronizarOffline() async {
    if (state.sesionId == null) return;
    final pendientes = await OfflineDbService.getPendientesPorSesion(state.sesionId!);
    if (pendientes.isEmpty) return;

    try {
      await ApiService.post(ApiConstants.offlineSincronizar, {
        'sesion_id': state.sesionId,
        'registros': pendientes.map((r) => {
          'lat': r['lat'], 'lng': r['lng'],
          'accuracy': r['accuracy'], 'tipo': r['tipo'],
          'registrado_en': r['registrado_en'],
        }).toList(),
      });
      await OfflineDbService.marcarSincronizados(state.sesionId!);
    } catch (_) {
      // Reintentar en el próximo heartbeat
    }
  }

  void _iniciarHeartbeats(int sesionId, double lat, double lng, double accuracy) {
    // El timer se maneja en la pantalla con un Timer.periodic
    // para tener acceso al contexto de ubicación actual
  }

  Future<bool> _tieneInternet() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  void resetMensaje() => state = state.copyWith(mensaje: null, estado: AsistenciaEstado.idle);
}

final asistenciaProvider = StateNotifierProvider<AsistenciaNotifier, AsistenciaState>(
  (ref) => AsistenciaNotifier(),
);