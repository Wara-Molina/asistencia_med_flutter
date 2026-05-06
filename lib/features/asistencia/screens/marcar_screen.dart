// lib/features/asistencia/screens/marcar_screen.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/background_service.dart';

import '../../auth/providers/auth_provider.dart';

import '../models/clase_model.dart';

import '../providers/asistencia_provider.dart';
import '../providers/ubicacion_provider.dart';

class MarcarScreen extends ConsumerStatefulWidget {

  const MarcarScreen({super.key});

  @override
  ConsumerState<MarcarScreen>
      createState() => _MarcarScreenState();
}

class _MarcarScreenState
    extends ConsumerState<MarcarScreen> {

  final _localAuth =
      LocalAuthentication();

  Timer? _gpsTimer;

  Timer? _heartbeatTimer;

  bool _perimetroConfigurado = false;

  @override
  void initState() {

    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback((_) {

      _inicializar();
    });
  }

  @override
  void dispose() {

    _gpsTimer?.cancel();

    _heartbeatTimer?.cancel();

    super.dispose();
  }

  // ───────────────────────────────────────────
  // INIT
  // ───────────────────────────────────────────

  Future<void> _inicializar() async {

    await ref
        .read(asistenciaProvider.notifier)
        .cargarClasesHoy();

    await _configurarPerimetro();

    await ref
        .read(ubicacionProvider.notifier)
        .verificar();

    // GPS cada 15s
    _gpsTimer = Timer.periodic(

      const Duration(seconds: 15),

      (_) async {

        await ref
            .read(ubicacionProvider.notifier)
            .verificar();
      },
    );

    // Si ya había sesión
    final asistencia =
        ref.read(asistenciaProvider);

    if (asistencia.tieneSesionActiva) {

      _iniciarHeartbeats();
    }
  }

  // ───────────────────────────────────────────
  // CONFIGURAR PERÍMETRO
  // ───────────────────────────────────────────

  Future<void>
      _configurarPerimetro() async {

    final asistencia =
        ref.read(asistenciaProvider);

    if (
        asistencia.clasesHoy.isEmpty ||
        _perimetroConfigurado
    ) {
      return;
    }

    final clase =
        asistencia.clasesHoy.first;

    // Flutter solo valida círculo simple
    // Laravel/PostGIS valida polígonos reales

    if (

        clase.perimetroLat != null &&
        clase.perimetroLng != null &&
        clase.perimetroRadio != null

    ) {

      ref
          .read(ubicacionProvider.notifier)
          .configurarPerimetro(

            lat:
                clase.perimetroLat!,

            lng:
                clase.perimetroLng!,

            radio:
                clase.perimetroRadio!,
          );

      _perimetroConfigurado = true;
    }
  }

  // ───────────────────────────────────────────
  // HEARTBEATS
  // ───────────────────────────────────────────

  void _iniciarHeartbeats() {

    _heartbeatTimer?.cancel();

    _heartbeatTimer = Timer.periodic(

      const Duration(seconds: 60),

      (_) async {

        final ubicacion =
            ref.read(ubicacionProvider);

        if (

            ubicacion.lat == null ||
            ubicacion.lng == null

        ) {
          return;
        }

        await ref
            .read(asistenciaProvider.notifier)
            .enviarHeartbeat(

              lat:
                  ubicacion.lat!,

              lng:
                  ubicacion.lng!,

              accuracy:
                  ubicacion.accuracy ?? 999,
            );
      },
    );
  }

  // ───────────────────────────────────────────
  // BIOMETRÍA
  // ───────────────────────────────────────────

  Future<bool>
      _autenticarBiometria() async {

    try {

      final disponible =
          await _localAuth
              .canCheckBiometrics;

      if (!disponible) {

        _mostrarSnack(

          'Biometría no disponible',

          error: true,
        );

        return false;
      }

      return await _localAuth.authenticate(

        localizedReason:
            'Verifica tu identidad',

        options:
            const AuthenticationOptions(

          biometricOnly: false,

          stickyAuth: true,
        ),
      );

    } catch (_) {

      return false;
    }
  }

  // ───────────────────────────────────────────
  // BOTÓN MARCAR
  // ───────────────────────────────────────────

  Future<void>
      _onMarcarPressed() async {

    final ubicacion =
        ref.read(ubicacionProvider);

    final asistencia =
        ref.read(asistenciaProvider);

    // VALIDAR PERÍMETRO

    if (!ubicacion.dentroPerimetro) {

      _mostrarSnack(
        'Debes estar dentro del área autorizada',
      );

      return;
    }

    // VALIDAR GPS

    if (

        ubicacion.accuracy == null ||

        ubicacion.accuracy! > 20

    ) {

      _mostrarSnack(
        'Precisión GPS insuficiente',
      );

      return;
    }

    // MOCK LOCATION

    if (ubicacion.mockLocation) {

      _mostrarSnack(
        'Ubicación simulada detectada',
      );

      return;
    }

    // BIOMETRÍA

    final auth =
        await _autenticarBiometria();

    if (!auth) {

      _mostrarSnack(
        'Autenticación cancelada',
      );

      return;
    }

    bool ok = false;

    // ─────────────────────────────────────────
    // SALIDA
    // ─────────────────────────────────────────

    if (asistencia.tieneSesionActiva) {

      ok = await ref
          .read(asistenciaProvider.notifier)
          .marcarSalida(

            lat:
                ubicacion.lat!,

            lng:
                ubicacion.lng!,

            accuracy:
                ubicacion.accuracy!,
          );

      if (ok) {

        _heartbeatTimer?.cancel();

        await BackgroundService.stop();
      }
    }

    // ─────────────────────────────────────────
    // ENTRADA
    // ─────────────────────────────────────────

    else {

      if (asistencia.clasesHoy.isEmpty) {

        _mostrarSnack(
          'No tienes clases programadas',
        );

        return;
      }

      ok = await ref
          .read(asistenciaProvider.notifier)
          .marcarEntrada(

            claseId:
                asistencia
                    .clasesHoy
                    .first
                    .id,

            lat:
                ubicacion.lat!,

            lng:
                ubicacion.lng!,

            accuracy:
                ubicacion.accuracy!,
          );

      if (ok) {

        _iniciarHeartbeats();

        await BackgroundService.start();
      }
    }

    if (mounted) {

      _mostrarResultado(ok);
    }
  }

  // ───────────────────────────────────────────
  // RESULTADO
  // ───────────────────────────────────────────

  void _mostrarResultado(bool ok) {

    final asistencia =
        ref.read(asistenciaProvider);

    _mostrarSnack(

      asistencia.mensaje
          ?? (ok
              ? 'Operación exitosa'
              : 'Error'),

      error: !ok,
    );
  }

  // ───────────────────────────────────────────
  // SNACKBAR
  // ───────────────────────────────────────────

  void _mostrarSnack(

    String msg, {

    bool error = false,

  }) {

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(

        content: Text(msg),

        backgroundColor:

            error
                ? AppColors.error
                : AppColors.success,

        behavior:
            SnackBarBehavior.floating,

        shape:
            RoundedRectangleBorder(

          borderRadius:
              BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final ubicacion =
        ref.watch(ubicacionProvider);

    final asistencia =
        ref.watch(asistenciaProvider);

    final auth =
        ref.watch(authProvider);

    final cargando =
        asistencia.estado ==
        AsistenciaEstado.cargando;

    final dentro =
        ubicacion.dentroPerimetro;

    final sesionActiva =
        asistencia.tieneSesionActiva;

    return Scaffold(

      backgroundColor:
          AppColors.background,

      body: Center(

        child: Padding(

          padding:
              const EdgeInsets.all(24),

          child: Column(

            mainAxisAlignment:
                MainAxisAlignment.center,

            children: [

              Text(

                auth.user?.name ?? '',

                style: const TextStyle(

                  fontSize: 22,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Text(

                dentro
                    ? 'Dentro del perímetro'
                    : 'Fuera del perímetro',

                style: TextStyle(

                  color:

                      dentro
                          ? AppColors.success
                          : AppColors.error,

                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 10),

              if (ubicacion.accuracy != null)

                Text(

                  'Precisión: '
                  '${ubicacion.accuracy!.toStringAsFixed(1)} m',
                ),

              const SizedBox(height: 40),

              SizedBox(

                width: double.infinity,

                height: 60,

                child: ElevatedButton(

                  onPressed:

                      cargando
                          ? null
                          : _onMarcarPressed,

                  style:
                      ElevatedButton.styleFrom(

                    backgroundColor:

                        sesionActiva
                            ? AppColors.error
                            : AppColors.primary500,
                  ),

                  child:

                      cargando

                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )

                          : Text(

                              sesionActiva
                                  ? 'MARCAR SALIDA'
                                  : 'MARCAR ENTRADA',

                              style: const TextStyle(

                                color: Colors.white,

                                fontSize: 18,

                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}