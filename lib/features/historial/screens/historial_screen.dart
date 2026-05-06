// lib/features/historial/screens/historial_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/api_service.dart';
import '../../../core/constants/api_constants.dart';

final historialProvider =
    FutureProvider<List<dynamic>>((ref) async {

  final res = await ApiService.get(
    ApiConstants.historial,
  );

  return List<dynamic>.from(
    res.data['data'] ?? [],
  );
});


final resumenProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {

  final res = await ApiService.get(
    ApiConstants.resumen,
  );

  return Map<String, dynamic>.from(
    res.data ?? {},
  );
});
class HistorialScreen extends ConsumerWidget {
  const HistorialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historial = ref.watch(historialProvider);
    final resumen   = ref.watch(resumenProvider);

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
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Mi historial',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text('Registro de asistencias',
                  style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
              ]),
            ),
          ),
        ),

        Expanded(child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(historialProvider);
            ref.invalidate(resumenProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              // Resumen estadístico
              resumen.when(
                data: (data) => _ResumenCards(data: data),
                loading: () => const SizedBox(height: 80,
                  child: Center(child: CircularProgressIndicator())),
                error: (_, __) => const SizedBox(),
              ),
              const SizedBox(height: 16),

              // Lista
              historial.when(
                data: (items) => items.isEmpty
                  ? _EmptyState()
                  : Column(children: items.map((i) => _HistorialItem(item: i)).toList()),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => _ErrorState(onRetry: () => ref.invalidate(historialProvider)),
              ),
            ]),
          ),
        )),
      ]),
    );
  }
}

class _ResumenCards extends StatelessWidget {
  final Map data;
  const _ResumenCards({required this.data});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _StatCard(label: 'Total', value: '${data['total'] ?? 0}', color: AppColors.primary500),
      const SizedBox(width: 10),
      _StatCard(label: 'Presentes', value: '${data['aprobadas'] ?? 0}', color: AppColors.success),
      const SizedBox(width: 10),
      _StatCard(
        label: 'Asistencia',
        value: '${data['porcentaje_asistencia'] ?? 0}%',
        color: (data['porcentaje_asistencia'] ?? 0) >= 75 ? AppColors.success : AppColors.error,
      ),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceBorder, width: 0.5),
      ),
      child: Column(children: [
        Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w600)),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ]),
    ));
  }
}

class _HistorialItem extends StatelessWidget {
  final Map item;
  const _HistorialItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final aprobada = item['resultado'] == 'aprobada';
    final pct      = (item['porcentaje'] as num?)?.toStringAsFixed(1) ?? '0';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceBorder, width: 0.5),
      ),
      child: Row(children: [
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            color: aprobada ? AppColors.successBg : AppColors.errorBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            aprobada ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
            color: aprobada ? AppColors.success : AppColors.error,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item['clase'] ?? 'Clase',
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 3),
          Text(
            '${item['fecha'] ?? ''} · ${item['hora_entrada'] ?? ''}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('$pct%',
            style: TextStyle(
              color: aprobada ? AppColors.success : AppColors.error,
              fontSize: 16, fontWeight: FontWeight.w600,
            )),
          const SizedBox(height: 3),
          Text(aprobada ? 'Presente' : 'Ausente',
            style: TextStyle(
              color: aprobada ? AppColors.success : AppColors.error,
              fontSize: 11,
            )),
        ]),
      ]),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(children: [
        Icon(Icons.history_rounded, size: 56, color: AppColors.surfaceBorder),
        const SizedBox(height: 12),
        const Text('Sin registros de asistencia',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
      ]),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.textMuted),
      const SizedBox(height: 12),
      const Text('Error al cargar historial',
        style: TextStyle(color: AppColors.textSecondary)),
      const SizedBox(height: 12),
      ElevatedButton(onPressed: onRetry, child: const Text('Reintentar')),
    ]);
  }
}