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
    const Color.fromARGB(255, 156, 168, 181),

    body: Column(

      children: [

        // ─────────────────────────────────────
        // HEADER
        // ─────────────────────────────────────

        Container(

          padding:
              const EdgeInsets.fromLTRB(
            24,
            20,
            24,
            32,
          ),

          decoration: const BoxDecoration(

            gradient: LinearGradient(

              colors: [

                Color(0xFF0F172A),

                Color(0xFF1E3A8A),
              ],

              begin: Alignment.topLeft,

              end: Alignment.bottomRight,
            ),

            borderRadius:
                BorderRadius.only(

              bottomLeft:
                  Radius.circular(28),

              bottomRight:
                  Radius.circular(28),
            ),
          ),

          child: SafeArea(

            bottom: false,

            child: Row(

              children: [

                Container(

                  width: 60,

                  height: 60,

                  decoration: BoxDecoration(

                    color:
                        Colors.white.withOpacity(0.15),

                    borderRadius:
                        BorderRadius.circular(18),
                  ),

                  child: const Icon(

                    Icons.local_hospital_rounded,

                    color: Colors.white,

                    size: 30,
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Text(

                        'Bienvenido',

                        style: TextStyle(

                          color:
                              Colors.white.withOpacity(0.7),

                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(

                        auth.user?.name ?? '',

                        style: const TextStyle(

                          color: Colors.white,

                          fontSize: 22,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // ─────────────────────────────────────
        // BODY
        // ─────────────────────────────────────

        Expanded(

          child: SingleChildScrollView(

            padding:
                const EdgeInsets.all(20),

            child: Column(

              children: [

                // GPS CARD

                Container(

                  width: double.infinity,

                  padding:
                      const EdgeInsets.all(20),

                  decoration: BoxDecoration(

                    color: Colors.white,

                    borderRadius:
                        BorderRadius.circular(24),

                    boxShadow: [

                      BoxShadow(

                        color:
                            Colors.black.withOpacity(0.05),

                        blurRadius: 18,

                        offset:
                            const Offset(0, 8),
                      ),
                    ],
                  ),

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Row(

                        children: [

                          Container(

                            width: 14,

                            height: 14,

                            decoration: BoxDecoration(

                              color:

                                  dentro
                                      ? AppColors.success
                                      : AppColors.error,

                              shape:
                                  BoxShape.circle,
                            ),
                          ),

                          const SizedBox(width: 10),

                          Text(

                            dentro
                                ? 'Dentro del perímetro'
                                : 'Fuera del perímetro',

                            style: TextStyle(

                              color:

                                  dentro
                                      ? AppColors.success
                                      : AppColors.error,

                              fontSize: 17,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      if (ubicacion.accuracy != null)

                        Row(

                          children: [

                            const Icon(

                              Icons.gps_fixed,

                              color:
                                  AppColors.primary500,
                            ),

                            const SizedBox(width: 10),

                            Text(

                              'Precisión GPS: '
                              '${ubicacion.accuracy!.toStringAsFixed(1)} m',

                              style: const TextStyle(

                                fontSize: 15,

                                color:
                                    AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // BOTÓN PREMIUM

                Container(

                  width: double.infinity,

                  decoration: BoxDecoration(

                    gradient: LinearGradient(

                      colors:

                          sesionActiva

                              ? [

                                  const Color(0xFFDC2626),

                                  const Color(0xFF991B1B),
                                ]

                              : [

                                  const Color(0xFF2563EB),

                                  const Color(0xFF1D4ED8),
                                ],
                    ),

                    borderRadius:
                        BorderRadius.circular(24),

                    boxShadow: [

                      BoxShadow(

                        color:
                            Colors.black.withOpacity(0.18),

                        blurRadius: 18,

                        offset:
                            const Offset(0, 10),
                      ),
                    ],
                  ),

                  child: Material(

                    color: Colors.transparent,

                    child: InkWell(

                      borderRadius:
                          BorderRadius.circular(24),

                      onTap:

                          cargando
                              ? null
                              : _onMarcarPressed,

                      child: Padding(

                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 26,
                        ),

                        child: Column(

                          children: [

                            Icon(

                              sesionActiva

                                  ? Icons.logout_rounded

                                  : Icons.fingerprint_rounded,

                              color: Colors.white,

                              size: 48,
                            ),

                            const SizedBox(height: 14),

                            Text(

                              sesionActiva
                                  ? 'MARCAR SALIDA'
                                  : 'MARCAR ENTRADA',

                              style: const TextStyle(

                                color: Colors.white,

                                fontSize: 19,

                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(

                              sesionActiva
                                  ? 'Finalizar monitoreo'
                                  : 'Iniciar asistencia',

                              style: TextStyle(

                                color:
                                    Colors.white.withOpacity(0.8),

                                fontSize: 13,
                              ),
                            ),

                            if (cargando) ...[

                              const SizedBox(height: 18),

                              const CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // INFO CARD

                Container(

                  width: double.infinity,

                  padding:
                      const EdgeInsets.all(18),

                  decoration: BoxDecoration(

                    color: Colors.white,

                    borderRadius:
                        BorderRadius.circular(22),

                    boxShadow: [

                      BoxShadow(

                        color:
                            Colors.black.withOpacity(0.04),

                        blurRadius: 14,

                        offset:
                            const Offset(0, 5),
                      ),
                    ],
                  ),

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      const Text(

                        'Monitoreo activo',

                        style: TextStyle(

                          fontSize: 17,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(

                        '• Verificación GPS cada 60 segundos',

                        style: TextStyle(

                          color:
                              Colors.grey.shade700,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(

                        '• Funciona sin internet',

                        style: TextStyle(

                          color:
                              Colors.grey.shade700,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(

                        '• Validación biométrica activa',

                        style: TextStyle(

                          color:
                              Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
} 
} 