// lib/features/asistencia/screens/marcar_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../../../core/constants/app_colors.dart';
import '../providers/asistencia_provider.dart';
import '../providers/ubicacion_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/clase_model.dart';

class MarcarScreen extends ConsumerStatefulWidget {
  const MarcarScreen({super.key});
  @override
  ConsumerState<MarcarScreen> createState() => _MarcarScreenState();
}

class _MarcarScreenState extends ConsumerState<MarcarScreen> {
  final _localAuth = LocalAuthentication();
  Timer? _gpsTimer;
  Timer? _heartbeatTimer;
  bool _perimetroCargado = false;

  @override
  void initState() {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _cargarTodo();
  });
    super.initState();
  }

  @override
  void dispose() {
    _gpsTimer?.cancel();
    _heartbeatTimer?.cancel();
    super.dispose();
  }

  // ✅ Carga clases primero, luego configura perímetro, luego verifica GPS
  Future<void> _cargarTodo() async {
    await ref.read(asistenciaProvider.notifier).cargarClasesHoy();
    _configurarYVerificar();
    // GPS cada 15 segundos
    _gpsTimer = Timer.periodic(
      const Duration(seconds: 15), (_) => _configurarYVerificar());
  }

  void _configurarYVerificar() {
    final asistencia = ref.read(asistenciaProvider);
    if (asistencia.clasesHoy.isNotEmpty) {
      final clase = asistencia.clasesHoy.first;
      if (clase.perimetroLat != null &&
          clase.perimetroLng != null &&
          clase.perimetroRadio != null) {
        ref.read(ubicacionProvider.notifier).configurarPerimetro(
          clase.perimetroLat!,
          clase.perimetroLng!,
          clase.perimetroRadio!,
        );
        _perimetroCargado = true;
      }
    }
    ref.read(ubicacionProvider.notifier).verificar();
  }

void _verificarUbicacion() => _configurarYVerificar();

  void _iniciarHeartbeats() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(
      const Duration(seconds: 60), (_) async {
        final ubicacion = ref.read(ubicacionProvider);
        if (ubicacion.lat != null) {
          await ref.read(asistenciaProvider.notifier).enviarHeartbeat(
            lat: ubicacion.lat!,
            lng: ubicacion.lng!,
            accuracy: ubicacion.accuracy!,
          );
        }
      });
  }

  Future<void> _onMarcarPressed() async {
    final ubicacion  = ref.read(ubicacionProvider);
    final asistencia = ref.read(asistenciaProvider);
    if (!ubicacion.dentroPerimetro) return;

    final autenticado = await _autenticarHuella();
    if (!autenticado) return;

    bool ok;
    if (asistencia.tieneSesionActiva) {
      ok = await ref.read(asistenciaProvider.notifier).marcarSalida(
        lat: ubicacion.lat!,
        lng: ubicacion.lng!,
        accuracy: ubicacion.accuracy ?? 10,
      );
      if (ok) _heartbeatTimer?.cancel();
    } else {
      if (asistencia.clasesHoy.isEmpty) return;
      ok = await ref.read(asistenciaProvider.notifier).marcarEntrada(
        claseId: asistencia.clasesHoy.first.id,
        lat: ubicacion.lat!,
        lng: ubicacion.lng!,
        accuracy: ubicacion.accuracy ?? 10,
      );
      if (ok) _iniciarHeartbeats();
    }
    if (mounted) _mostrarResultado(ok);
  }

  Future<bool> _autenticarHuella() async {
    try {
      final disponible = await _localAuth.canCheckBiometrics;
      if (!disponible) {
        _mostrarSnack('Huella no disponible — acceso directo para pruebas', error: false);
        return true; // ✅ Para pruebas, si no hay huella permite igual
      }
      return await _localAuth.authenticate(
        localizedReason: 'Verifica tu identidad para registrar asistencia',
        options: const AuthenticationOptions(
          biometricOnly: false, 
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return true;
    }
  }

  void _mostrarResultado(bool ok) {
    final msg = ref.read(asistenciaProvider).mensaje ?? (ok ? 'Exitoso' : 'Error');
    _mostrarSnack(msg, error: !ok);
  }

  void _mostrarSnack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? AppColors.error : AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ubicacion  = ref.watch(ubicacionProvider);
    final asistencia = ref.watch(asistenciaProvider);
    final auth       = ref.watch(authProvider);

    final dentroPerimetro = ubicacion.dentroPerimetro;
    final sesionActiva    = asistencia.tieneSesionActiva;
    final cargando        = asistencia.estado == AsistenciaEstado.cargando;
    final sinClases       = asistencia.clasesHoy.isEmpty &&
                            asistencia.estado != AsistenciaEstado.cargando;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(children: [
        // Header
        Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Row(children: [
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Marcar asistencia',
                      style: TextStyle(color: Colors.white, fontSize: 20,
                          fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(auth.user?.name ?? '',
                      style: TextStyle(color: Colors.white.withOpacity(0.6),
                          fontSize: 13)),
                  ],
                )),
                if (sesionActiva)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.success.withOpacity(0.4)),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(width: 7, height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.success, shape: BoxShape.circle)),
                      const SizedBox(width: 5),
                      const Text('En clase',
                        style: TextStyle(color: AppColors.success, fontSize: 11)),
                    ]),
                  ),
              ]),
            ),
          ),
        ),

        // Contenido
        Expanded(child: RefreshIndicator(
          onRefresh: () async => _cargarTodo(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(children: [

              // Clase
              if (cargando && asistencia.clasesHoy.isEmpty)
                const _LoadingCard()
              else if (sinClases)
                _SinClasesCard(onRefresh: _cargarTodo)
              else if (asistencia.clasesHoy.isNotEmpty)
                _ClaseCard(
                  clase: asistencia.clasesHoy.first,
                  sesionActiva: sesionActiva,
                ),

              const SizedBox(height: 14),

              // GPS
              _UbicacionCard(
                ubicacion: ubicacion,
                onRefresh: _verificarUbicacion,
              ),

              const SizedBox(height: 14),

              // Botón
              _BotonMarcar(
                habilitado: dentroPerimetro && !cargando &&
                            asistencia.clasesHoy.isNotEmpty,
                cargando: cargando,
                sesionActiva: sesionActiva,
                onPressed: _onMarcarPressed,
              ),

              if (sesionActiva) ...[
                const SizedBox(height: 14),
                _HeartbeatInfo(sesionId: asistencia.sesionId),
              ],
            ]),
          ),
        )),
      ]),
    );
  }
}

// ── Widgets ──────────────────────────────────────────────────

class _ClaseCard extends StatelessWidget {
  final ClaseModel clase;
  final bool sesionActiva;
  const _ClaseCard({required this.clase, required this.sesionActiva});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceBorder, width: 0.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: sesionActiva ? AppColors.successBg : AppColors.primary50,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            sesionActiva ? 'En curso' : 'Clase de hoy',
            style: TextStyle(
              color: sesionActiva ? AppColors.success : AppColors.primary600,
              fontSize: 11, fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(clase.nombre,
          style: const TextStyle(color: AppColors.textPrimary,
              fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Row(children: [
          const Icon(Icons.schedule_rounded, size: 14, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Text('${clase.horaInicio} — ${clase.horaFin}',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(width: 12),
          const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Expanded(child: Text(clase.perimetroNombre,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            overflow: TextOverflow.ellipsis)),
        ]),
        if (clase.perimetroRadio != null) ...[
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.radar, size: 14, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text('Radio: ${clase.perimetroRadio!.toStringAsFixed(0)}m',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ]),
        ],
      ]),
    );
  }
}

class _SinClasesCard extends StatelessWidget {
  final VoidCallback onRefresh;
  const _SinClasesCard({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceBorder, width: 0.5),
      ),
      child: Column(children: [
        Icon(Icons.event_busy_rounded, size: 40, color: AppColors.textMuted),
        const SizedBox(height: 10),
        const Text('Sin clases programadas hoy',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh, size: 16),
          label: const Text('Actualizar'),
        ),
      ]),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: AppColors.surfaceBorder.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(child: CircularProgressIndicator(
        color: AppColors.primary400, strokeWidth: 2)),
    );
  }
}

class _UbicacionCard extends StatelessWidget {
final UbicacionState ubicacion;
  final VoidCallback onRefresh;
  const _UbicacionCard({required this.ubicacion, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final cargando   = ubicacion.estado == UbicacionEstado.cargando;
    final dentro     = ubicacion.dentroPerimetro;
    final sinPermiso = ubicacion.estado == UbicacionEstado.sinPermiso;
    final inicial    = ubicacion.estado == UbicacionEstado.inicial;

    Color bgColor     = AppColors.warningBg;
    Color borderColor = AppColors.warning.withOpacity(0.4);
    Color textColor   = AppColors.warning;
    IconData icon     = Icons.gps_not_fixed_rounded;

    if (dentro) {
      bgColor = AppColors.successBg;
      borderColor = AppColors.successBorder;
      textColor = AppColors.success;
      icon = Icons.gps_fixed_rounded;
    } else if (!cargando && !inicial &&
               ubicacion.estado != UbicacionEstado.sinPermiso) {
      bgColor = AppColors.errorBg;
      borderColor = AppColors.errorBorder;
      textColor = AppColors.error;
      icon = Icons.gps_not_fixed_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Row(children: [
        if (cargando)
          SizedBox(width: 18, height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: textColor))
        else
          Icon(icon, color: textColor, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(
          cargando ? 'Obteniendo ubicación...' :
          inicial  ? 'Iniciando GPS...' :
          sinPermiso ? 'Permiso de ubicación requerido' :
          ubicacion.mensaje,
          style: TextStyle(color: textColor, fontSize: 13,
              fontWeight: FontWeight.w500),
        )),
        if (!cargando)
          GestureDetector(
            onTap: onRefresh,
            child: Icon(Icons.refresh_rounded, color: textColor, size: 18),
          ),
      ]),
    );
  }
}

class _BotonMarcar extends StatelessWidget {
  final bool habilitado;
  final bool cargando;
  final bool sesionActiva;
  final VoidCallback onPressed;

  const _BotonMarcar({
    required this.habilitado,
    required this.cargando,
    required this.sesionActiva,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: habilitado ? AppColors.buttonGradient : null,
          color: habilitado ? null : AppColors.surfaceBorder,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: habilitado ? onPressed : null,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(children: [
                if (cargando)
                  const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                else
                  Icon(
                    sesionActiva
                      ? Icons.logout_rounded
                      : Icons.fingerprint_rounded,
                    color: habilitado ? Colors.white : AppColors.textMuted,
                    size: 36,
                  ),
                const SizedBox(height: 8),
                Text(
                  cargando ? 'Procesando...' :
                  sesionActiva ? 'Marcar salida' : 'Marcar entrada',
                  style: TextStyle(
                    color: habilitado ? Colors.white : AppColors.textMuted,
                    fontSize: 16, fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  habilitado
                    ? 'Toca para verificar con huella digital'
                    : 'Acércate al área autorizada para habilitar',
                  style: TextStyle(
                    color: habilitado ? Colors.white60 : AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeartbeatInfo extends ConsumerWidget {
  final int? sesionId;
  const _HeartbeatInfo({this.sesionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary100, width: 0.5),
      ),
      child: Row(children: [
        const Icon(Icons.wifi_tethering_rounded,
            color: AppColors.primary400, size: 18),
        const SizedBox(width: 10),
        const Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Monitoreo activo',
              style: TextStyle(color: AppColors.textPrimary,
                  fontSize: 13, fontWeight: FontWeight.w500)),
            Text('Enviando confirmaciones cada 60 segundos',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          ],
        )),
        Container(width: 8, height: 8,
          decoration: const BoxDecoration(
            color: AppColors.success, shape: BoxShape.circle)),
      ]),
    );
  }
}