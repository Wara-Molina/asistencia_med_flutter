// lib/shared/widgets/loading_widget.dart
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_colors.dart';

/// Shimmer genérico para cualquier lista o card
class LoadingWidget extends StatelessWidget {
  final int itemCount;
  final double itemHeight;

  const LoadingWidget({
    super.key,
    this.itemCount = 4,
    this.itemHeight = 72,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(itemCount, (i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Shimmer.fromColors(
          baseColor: AppColors.surfaceBorder,
          highlightColor: AppColors.primary50,
          child: Container(
            height: itemHeight,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      )),
    );
  }
}

/// Shimmer para el card de clase en MarcarScreen
class LoadingClaseCard extends StatelessWidget {
  const LoadingClaseCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceBorder,
      highlightColor: AppColors.primary50,
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

/// Shimmer para las tarjetas de resumen en HistorialScreen
class LoadingResumenCards extends StatelessWidget {
  const LoadingResumenCards({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (i) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(right: i < 2 ? 10 : 0),
          child: Shimmer.fromColors(
            baseColor: AppColors.surfaceBorder,
            highlightColor: AppColors.primary50,
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      )),
    );
  }
}

/// Indicador de carga centrado con texto opcional
class LoadingCenter extends StatelessWidget {
  final String? mensaje;
  const LoadingCenter({super.key, this.mensaje});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            color: AppColors.primary400,
            strokeWidth: 3,
          ),
          if (mensaje != null) ...[
            const SizedBox(height: 14),
            Text(
              mensaje!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}