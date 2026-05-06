// lib/core/providers/providers.dart

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/api_service.dart';
import '../services/offline_db_service.dart';

// ─────────────────────────────────────────────
// API SERVICE
// ─────────────────────────────────────────────

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

// ─────────────────────────────────────────────
// CONECTIVIDAD
// ─────────────────────────────────────────────

final conectividadProvider =
    StreamProvider<ConnectivityResult>((ref) {

  return Connectivity()
      .onConnectivityChanged
      .map((results) {

    if (results.isEmpty) {
      return ConnectivityResult.none;
    }

    return results.first;
  });
});

// ─────────────────────────────────────────────
// ¿HAY INTERNET?
// ─────────────────────────────────────────────

final tieneInternetProvider = Provider<bool>((ref) {

  final conectividad =
      ref.watch(conectividadProvider);

  return conectividad.when(

    data: (result) {

      return result != ConnectivityResult.none;
    },

    loading: () => true,

    error: (_, __) => false,
  );
});

// ─────────────────────────────────────────────
// ESTADO GLOBAL SESIÓN ACTIVA
// ─────────────────────────────────────────────

final sesionActivaProvider =
    StateProvider<int?>((ref) {

  return null;
});

// ─────────────────────────────────────────────
// ESTADO TRACKING GPS
// ─────────────────────────────────────────────

final trackingActivoProvider =
    StateProvider<bool>((ref) {

  return false;
});

// ─────────────────────────────────────────────
// ESTADO FOREGROUND SERVICE
// ─────────────────────────────────────────────

final foregroundServiceProvider =
    StateProvider<bool>((ref) {

  return false;
});

// ─────────────────────────────────────────────
// HEARTBEATS OFFLINE PENDIENTES
// ─────────────────────────────────────────────

final heartbeatsPendientesProvider =
    FutureProvider.family<int, int>((
      ref,
      sesionId,
    ) async {

  return OfflineDbService
      .contarPendientes(sesionId);
});

// ─────────────────────────────────────────────
// STREAM TOTAL PENDIENTES
// ─────────────────────────────────────────────

final totalPendientesProvider =
    StreamProvider<int>((ref) async* {

  while (true) {

    final total =
        await OfflineDbService
            .contarTodosPendientes();

    yield total;

    await Future.delayed(
      const Duration(seconds: 5),
    );
  }
});

// ─────────────────────────────────────────────
// GPS PRECISION
// ─────────────────────────────────────────────

final gpsPrecisionProvider =
    StateProvider<double?>((ref) {

  return null;
});

// ─────────────────────────────────────────────
// GPS DENTRO PERÍMETRO
// ─────────────────────────────────────────────

final dentroPerimetroProvider =
    StateProvider<bool>((ref) {

  return false;
});

// ─────────────────────────────────────────────
// MOCK LOCATION DETECTADA
// ─────────────────────────────────────────────

final mockLocationProvider =
    StateProvider<bool>((ref) {

  return false;
});

// ─────────────────────────────────────────────
// ROOT DETECTADO
// ─────────────────────────────────────────────

final rootDetectadoProvider =
    StateProvider<bool>((ref) {

  return false;
});

// ─────────────────────────────────────────────
// EMULADOR DETECTADO
// ─────────────────────────────────────────────

final emuladorDetectadoProvider =
    StateProvider<bool>((ref) {

  return false;
});

// ─────────────────────────────────────────────
// BATERÍA
// ─────────────────────────────────────────────

final bateriaProvider =
    StateProvider<int?>((ref) {

  return null;
});

// ─────────────────────────────────────────────
// ÚLTIMO HEARTBEAT
// ─────────────────────────────────────────────

final ultimoHeartbeatProvider =
    StateProvider<DateTime?>((ref) {

  return null;
});

// ─────────────────────────────────────────────
// TIMER TRACKING
// ─────────────────────────────────────────────

final trackingTimerProvider =
    StateProvider<Timer?>((ref) {

  return null;
});