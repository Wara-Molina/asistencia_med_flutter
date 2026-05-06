 // lib/features/asistencia/providers/ubicacion_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

enum UbicacionEstado { inicial, cargando, ok, fuera, sinPermiso, error }

class UbicacionState {
  final UbicacionEstado estado;
  final double? lat;
  final double? lng;
  final double? accuracy;
  final String mensaje;

  const UbicacionState({
    this.estado = UbicacionEstado.inicial,
    this.lat,
    this.lng,
    this.accuracy,
    this.mensaje = '',
  });

  bool get dentroPerimetro => estado == UbicacionEstado.ok;
}

class UbicacionNotifier extends StateNotifier<UbicacionState> {
  UbicacionNotifier() : super(const UbicacionState());

  // Configuración del perímetro (se establece desde la pantalla)
  double? _latCentro;
  double? _lngCentro;
  double? _radioMetros;

  void configurarPerimetro(double lat, double lng, double radio) {
    _latCentro = lat;
    _lngCentro = lng;
    _radioMetros = radio;
  }

  Future<void> verificar() async {
    state = const UbicacionState(estado: UbicacionEstado.cargando, mensaje: 'Obteniendo ubicación...');

    try {
      // Verificar permisos
      LocationPermission permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }
      if (permiso == LocationPermission.denied || permiso == LocationPermission.deniedForever) {
        state = const UbicacionState(
          estado: UbicacionEstado.sinPermiso,
          mensaje: 'Permiso de ubicación requerido',
        );
        return;
      }

      // Obtener posición actual
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );

      // Validar perímetro si está configurado
      if (_latCentro == null || _lngCentro == null || _radioMetros == null) {
        state = UbicacionState(
          estado: UbicacionEstado.inicial,
          lat: pos.latitude,
          lng: pos.longitude,
          accuracy: pos.accuracy,
          mensaje: 'Esperando configuración del perímetro...',
        );
        return;
      }

      // Calcular distancia al centro del perímetro
      final distancia = Geolocator.distanceBetween(
        pos.latitude, pos.longitude,
        _latCentro!, _lngCentro!,
      );

      final dentro = distancia <= _radioMetros! && pos.accuracy <= 20;

      state = UbicacionState(
        estado: dentro ? UbicacionEstado.ok : UbicacionEstado.fuera,
        lat: pos.latitude,
        lng: pos.longitude,
        accuracy: pos.accuracy,
        mensaje: dentro
            ? 'Dentro del perímetro · Precisión ${pos.accuracy.toStringAsFixed(0)}m'
            : 'Fuera del perímetro · ${distancia.toStringAsFixed(0)}m del aula',
      );
    } catch (e) {
      state = UbicacionState(
        estado: UbicacionEstado.error,
        mensaje: 'Error al obtener ubicación: ${e.toString()}',
      );
    }
  }
}

final ubicacionProvider = StateNotifierProvider<UbicacionNotifier, UbicacionState>(
  (ref) => UbicacionNotifier(),
);