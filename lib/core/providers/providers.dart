// lib/core/providers/providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/api_service.dart';
import '../services/offline_db_service.dart';

/// Estado global de conectividad
final conectividadProvider = StreamProvider<ConnectivityResult>((ref) {
  return Connectivity().onConnectivityChanged.map((results) {
    return results.isNotEmpty ? results.first : ConnectivityResult.none;
  });
});

/// ¿Tiene internet ahora mismo?
final tieneInternetProvider = Provider<bool>((ref) {
  final conectividad = ref.watch(conectividadProvider);
  return conectividad.when(
    data: (result) => result != ConnectivityResult.none,
    loading: () => true,  // Asumir que sí hasta saber
    error: (_, __) => false,
  );
});

/// Cantidad de heartbeats offline pendientes de sincronizar
/// Se usa para mostrar badge de advertencia en la UI
final heartbeatsPendientesProvider = FutureProvider.family<int, int>((ref, sesionId) async {
  return OfflineDbService.contarPendientes(sesionId);
});