// lib/features/asistencia/providers/ubicacion_provider.dart

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/constants/api_constants.dart';

// ─────────────────────────────────────────────
// ESTADOS
// ─────────────────────────────────────────────

enum UbicacionEstado {

  inicial,

  cargando,

  ok,

  fuera,

  sinPermiso,

  gpsDesactivado,

  precisionBaja,

  mockLocation,

  error,
}

// ─────────────────────────────────────────────
// STATE
// ─────────────────────────────────────────────

class UbicacionState {

  final UbicacionEstado estado;

  final double? lat;

  final double? lng;

  final double? accuracy;

  final double? velocidad;

  final double? altitud;

  final bool gpsActivo;

  final bool mockLocation;

  final bool dentroPerimetro;

  final String mensaje;

  final DateTime? actualizadoEn;

  const UbicacionState({

    this.estado = UbicacionEstado.inicial,

    this.lat,

    this.lng,

    this.accuracy,

    this.velocidad,

    this.altitud,

    this.gpsActivo = false,

    this.mockLocation = false,

    this.dentroPerimetro = false,

    this.mensaje = '',

    this.actualizadoEn,
  });

  UbicacionState copyWith({

    UbicacionEstado? estado,

    double? lat,

    double? lng,

    double? accuracy,

    double? velocidad,

    double? altitud,

    bool? gpsActivo,

    bool? mockLocation,

    bool? dentroPerimetro,

    String? mensaje,

    DateTime? actualizadoEn,

  }) {

    return UbicacionState(

      estado:
          estado ?? this.estado,

      lat:
          lat ?? this.lat,

      lng:
          lng ?? this.lng,

      accuracy:
          accuracy ?? this.accuracy,

      velocidad:
          velocidad ?? this.velocidad,

      altitud:
          altitud ?? this.altitud,

      gpsActivo:
          gpsActivo ?? this.gpsActivo,

      mockLocation:
          mockLocation ?? this.mockLocation,

      dentroPerimetro:
          dentroPerimetro
              ?? this.dentroPerimetro,

      mensaje:
          mensaje ?? this.mensaje,

      actualizadoEn:
          actualizadoEn
              ?? this.actualizadoEn,
    );
  }
}

// ─────────────────────────────────────────────
// NOTIFIER
// ─────────────────────────────────────────────

class UbicacionNotifier
    extends StateNotifier<UbicacionState> {

  UbicacionNotifier()
      : super(const UbicacionState());

  StreamSubscription<Position>? _positionSub;

  // ───────────────────────────────────────────
  // CONFIG PERÍMETRO
  // ───────────────────────────────────────────

  double? _latCentro;

  double? _lngCentro;

  double? _radioMetros;

  void configurarPerimetro({

    required double lat,

    required double lng,

    required double radio,

  }) {

    _latCentro = lat;

    _lngCentro = lng;

    _radioMetros = radio;
  }

  // ───────────────────────────────────────────
  // VERIFICAR
  // ───────────────────────────────────────────

  Future<void> verificar() async {

    state = state.copyWith(

      estado: UbicacionEstado.cargando,

      mensaje: 'Verificando ubicación...',
    );

    try {

      // ───────────────────────────────────────
      // GPS activo
      // ───────────────────────────────────────

      final gpsActivo =
          await Geolocator
              .isLocationServiceEnabled();

      if (!gpsActivo) {

        state = state.copyWith(

          estado:
              UbicacionEstado.gpsDesactivado,

          gpsActivo: false,

          mensaje:
              'GPS desactivado',
        );

        return;
      }

      // ───────────────────────────────────────
      // Permisos
      // ───────────────────────────────────────

      var permiso =
          await Geolocator
              .checkPermission();

      if (
          permiso ==
          LocationPermission.denied
      ) {

        permiso =
            await Geolocator
                .requestPermission();
      }

      if (

          permiso ==
              LocationPermission.denied ||

          permiso ==
              LocationPermission.deniedForever

      ) {

        state = state.copyWith(

          estado:
              UbicacionEstado.sinPermiso,

          mensaje:
              'Permiso de ubicación requerido',
        );

        return;
      }

      // ───────────────────────────────────────
      // Posición actual
      // ───────────────────────────────────────

      final pos =
          await Geolocator
              .getCurrentPosition(

        desiredAccuracy:
            LocationAccuracy.best,

        timeLimit:
            const Duration(seconds: 15),
      );

      // ───────────────────────────────────────
      // Mock location
      // ───────────────────────────────────────

      final esMock =
          pos.isMocked;

      if (esMock) {

        state = state.copyWith(

          estado:
              UbicacionEstado.mockLocation,

          mockLocation: true,

          mensaje:
              'Ubicación simulada detectada',
        );

        return;
      }

      // ───────────────────────────────────────
      // Precisión
      // ───────────────────────────────────────

      final precisionOk =
          pos.accuracy <=
          ApiConstants
              .maxGpsAccuracyMeters;

      if (!precisionOk) {

        state = state.copyWith(

          estado:
              UbicacionEstado.precisionBaja,

          lat: pos.latitude,

          lng: pos.longitude,

          accuracy: pos.accuracy,

          velocidad: pos.speed,

          altitud: pos.altitude,

          gpsActivo: true,

          mockLocation: false,

          mensaje:
              'Precisión baja: '
              '${pos.accuracy.toStringAsFixed(0)}m',
        );

        return;
      }

      // ───────────────────────────────────────
      // Validar perímetro
      // ───────────────────────────────────────

      bool dentro = false;

      if (

          _latCentro != null &&
          _lngCentro != null &&
          _radioMetros != null

      ) {

        final distancia =
            Geolocator.distanceBetween(

          pos.latitude,
          pos.longitude,

          _latCentro!,
          _lngCentro!,
        );

        dentro =
            distancia <= _radioMetros!;
      }

      // ───────────────────────────────────────
      // ACTUALIZAR STATE
      // ───────────────────────────────────────

      state = state.copyWith(

        estado:
            dentro
                ? UbicacionEstado.ok
                : UbicacionEstado.fuera,

        lat:
            pos.latitude,

        lng:
            pos.longitude,

        accuracy:
            pos.accuracy,

        velocidad:
            pos.speed,

        altitud:
            pos.altitude,

        gpsActivo: true,

        mockLocation: false,

        dentroPerimetro:
            dentro,

        actualizadoEn:
            DateTime.now(),

        mensaje:
            dentro

                ? 'Dentro del área permitida'

                : 'Fuera del perímetro',
      );

    } catch (e) {

      state = state.copyWith(

        estado:
            UbicacionEstado.error,

        mensaje:
            'Error GPS: ${e.toString()}',
      );
    }
  }

  // ───────────────────────────────────────────
  // STREAM CONTINUO
  // ───────────────────────────────────────────

  Future<void> iniciarTracking() async {

    await detenerTracking();

    _positionSub =
        Geolocator
            .getPositionStream(

      locationSettings:

          const LocationSettings(

        accuracy:
            LocationAccuracy.best,

        distanceFilter: 5,
      ),

    ).listen((pos) {

      final dentro =
          _validarPerimetro(
            pos.latitude,
            pos.longitude,
          );

      state = state.copyWith(

        estado:
            dentro
                ? UbicacionEstado.ok
                : UbicacionEstado.fuera,

        lat:
            pos.latitude,

        lng:
            pos.longitude,

        accuracy:
            pos.accuracy,

        velocidad:
            pos.speed,

        altitud:
            pos.altitude,

        gpsActivo: true,

        mockLocation:
            pos.isMocked,

        dentroPerimetro:
            dentro,

        actualizadoEn:
            DateTime.now(),

        mensaje:
            dentro
                ? 'Tracking activo'
                : 'Fuera del perímetro',
      );
    });
  }

  // ───────────────────────────────────────────
  // DETENER TRACKING
  // ───────────────────────────────────────────

  Future<void> detenerTracking() async {

    await _positionSub?.cancel();

    _positionSub = null;
  }

  // ───────────────────────────────────────────
  // VALIDAR PERÍMETRO
  // ───────────────────────────────────────────

  bool _validarPerimetro(
    double lat,
    double lng,
  ) {

    if (

        _latCentro == null ||
        _lngCentro == null ||
        _radioMetros == null

    ) {

      return false;
    }

    final distancia =
        Geolocator.distanceBetween(

      lat,
      lng,

      _latCentro!,
      _lngCentro!,
    );

    return distancia <= _radioMetros!;
  }

  @override
  void dispose() {

    _positionSub?.cancel();

    super.dispose();
  }
}

// ─────────────────────────────────────────────
// PROVIDER
// ─────────────────────────────────────────────

final ubicacionProvider =
    StateNotifierProvider<
      UbicacionNotifier,
      UbicacionState
    >((ref) {

  return UbicacionNotifier();
});