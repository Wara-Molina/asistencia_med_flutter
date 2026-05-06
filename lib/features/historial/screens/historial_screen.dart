// lib/features/historial/screens/historial_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/services/api_service.dart';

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
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {

    final historial =
        ref.watch(historialProvider);

    final resumen =
        ref.watch(resumenProvider);

    return Scaffold(

      backgroundColor:
          const Color(0xFFF8FAFC),

      body: Column(

        children: [

          // ─────────────────────────────────
          // HEADER
          // ─────────────────────────────────

          Container(

            padding:
                const EdgeInsets.fromLTRB(
              24,
              20,
              24,
              30,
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

                    width: 58,

                    height: 58,

                    decoration: BoxDecoration(

                      color:
                          Colors.white.withOpacity(0.15),

                      borderRadius:
                          BorderRadius.circular(18),
                    ),

                    child: const Icon(

                      Icons.history_rounded,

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

                          'Historial',

                          style: TextStyle(

                            color:
                                Colors.white.withOpacity(0.7),

                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 4),

                        const Text(

                          'Registro de asistencias',

                          style: TextStyle(

                            color: Colors.white,

                            fontSize: 21,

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

          // ─────────────────────────────────
          // BODY
          // ─────────────────────────────────

          Expanded(

            child: RefreshIndicator(

              onRefresh: () async {

                ref.invalidate(
                  historialProvider,
                );

                ref.invalidate(
                  resumenProvider,
                );
              },

              child: SingleChildScrollView(

                physics:
                    const AlwaysScrollableScrollPhysics(),

                padding:
                    const EdgeInsets.all(20),

                child: Column(

                  children: [

                    // RESUMEN

                    resumen.when(

                      data: (data) {

                        return _ResumenCards(
                          data: data,
                        );
                      },

                      loading: () {

                        return const Padding(

                          padding:
                              EdgeInsets.all(40),

                          child:
                              CircularProgressIndicator(),
                        );
                      },

                      error: (_, __) {

                        return const SizedBox();
                      },
                    ),

                    const SizedBox(height: 22),

                    // HISTORIAL

                    historial.when(

                      data: (items) {

                        if (items.isEmpty) {

                          return const _EmptyState();
                        }

                        return Column(

                          children:

                              items.map((item) {

                            return _HistorialItem(
                              item: item,
                            );

                          }).toList(),
                        );
                      },

                      loading: () {

                        return const Padding(

                          padding:
                              EdgeInsets.all(50),

                          child:
                              CircularProgressIndicator(),
                        );
                      },

                      error: (_, __) {

                        return _ErrorState(

                          onRetry: () {

                            ref.invalidate(
                              historialProvider,
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// RESUMEN
// ─────────────────────────────────────────────

class _ResumenCards extends StatelessWidget {

  final Map data;

  const _ResumenCards({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {

    return Row(

      children: [

        _StatCard(

          title: 'Total',

          value:
              '${data['total'] ?? 0}',

          icon:
              Icons.assignment_rounded,

          color:
              AppColors.primary500,
        ),

        const SizedBox(width: 12),

        _StatCard(

          title: 'Presentes',

          value:
              '${data['aprobadas'] ?? 0}',

          icon:
              Icons.check_circle,

          color:
              AppColors.success,
        ),

        const SizedBox(width: 12),

        _StatCard(

          title: 'Asistencia',

          value:
              '${data['porcentaje_asistencia'] ?? 0}%',

          icon:
              Icons.bar_chart_rounded,

          color:
              (data['porcentaje_asistencia'] ?? 0) >= 75

                  ? AppColors.success

                  : AppColors.error,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// CARD ESTADÍSTICA
// ─────────────────────────────────────────────

class _StatCard extends StatelessWidget {

  final String title;

  final String value;

  final IconData icon;

  final Color color;

  const _StatCard({

    required this.title,

    required this.value,

    required this.icon,

    required this.color,
  });

  @override
  Widget build(BuildContext context) {

    return Expanded(

      child: Container(

        padding:
            const EdgeInsets.all(18),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius:
              BorderRadius.circular(22),

          boxShadow: [

            BoxShadow(

              color:
                  Colors.black.withOpacity(0.05),

              blurRadius: 14,

              offset:
                  const Offset(0, 5),
            ),
          ],
        ),

        child: Column(

          children: [

            Container(

              width: 42,

              height: 42,

              decoration: BoxDecoration(

                color:
                    color.withOpacity(0.12),

                borderRadius:
                    BorderRadius.circular(14),
              ),

              child: Icon(

                icon,

                color: color,
              ),
            ),

            const SizedBox(height: 14),

            Text(

              value,

              style: TextStyle(

                color: color,

                fontSize: 24,

                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(

              title,

              style: const TextStyle(

                color:
                    AppColors.textMuted,

                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ITEM HISTORIAL
// ─────────────────────────────────────────────

class _HistorialItem extends StatelessWidget {

  final Map item;

  const _HistorialItem({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {

    final aprobada =
        item['resultado'] == 'aprobada';

    final porcentaje =
        (item['porcentaje'] as num?)
            ?.toStringAsFixed(1) ?? '0';

    final color =

        aprobada

            ? AppColors.success

            : AppColors.error;

    return Container(

      margin:
          const EdgeInsets.only(
        bottom: 16,
      ),

      padding:
          const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(22),

        boxShadow: [

          BoxShadow(

            color:
                Colors.black.withOpacity(0.05),

            blurRadius: 14,

            offset:
                const Offset(0, 5),
          ),
        ],
      ),

      child: Row(

        children: [

          Container(

            width: 56,

            height: 56,

            decoration: BoxDecoration(

              color:
                  color.withOpacity(0.1),

              borderRadius:
                  BorderRadius.circular(18),
            ),

            child: Icon(

              aprobada

                  ? Icons.check_circle

                  : Icons.cancel_rounded,

              color: color,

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

                  item['clase'] ?? '',

                  style: const TextStyle(

                    color:
                        AppColors.textPrimary,

                    fontSize: 16,

                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(

                  '${item['fecha'] ?? ''} · '
                  '${item['hora_entrada'] ?? ''}',

                  style: const TextStyle(

                    color:
                        AppColors.textMuted,

                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          Column(

            crossAxisAlignment:
                CrossAxisAlignment.end,

            children: [

              Text(

                '$porcentaje%',

                style: TextStyle(

                  color: color,

                  fontSize: 20,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              Text(

                aprobada
                    ? 'Presente'
                    : 'Ausente',

                style: TextStyle(

                  color: color,

                  fontSize: 12,

                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// EMPTY
// ─────────────────────────────────────────────

class _EmptyState extends StatelessWidget {

  const _EmptyState();

  @override
  Widget build(BuildContext context) {

    return Padding(

      padding:
          const EdgeInsets.symmetric(
        vertical: 60,
      ),

      child: Column(

        children: [

          Container(

            width: 90,

            height: 90,

            decoration: BoxDecoration(

              color:
                  AppColors.primary50,

              borderRadius:
                  BorderRadius.circular(28),
            ),

            child: const Icon(

              Icons.history_rounded,

              size: 42,

              color:
                  AppColors.primary500,
            ),
          ),

          const SizedBox(height: 20),

          const Text(

            'Sin registros todavía',

            style: TextStyle(

              fontSize: 17,

              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(

            'Tus asistencias aparecerán aquí',

            style: TextStyle(

              color:
                  AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ERROR
// ─────────────────────────────────────────────

class _ErrorState extends StatelessWidget {

  final VoidCallback onRetry;

  const _ErrorState({
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {

    return Padding(

      padding:
          const EdgeInsets.symmetric(
        vertical: 60,
      ),

      child: Column(

        children: [

          const Icon(

            Icons.wifi_off_rounded,

            size: 58,

            color:
                AppColors.textMuted,
          ),

          const SizedBox(height: 14),

          const Text(

            'Error al cargar historial',

            style: TextStyle(

              fontSize: 15,

              color:
                  AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton(

            onPressed: onRetry,

            child: const Text(
              'Reintentar',
            ),
          ),
        ],
      ),
    );
  }
}