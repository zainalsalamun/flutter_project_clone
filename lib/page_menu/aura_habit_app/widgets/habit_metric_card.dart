import 'package:flutter/material.dart';
import '../core/aura_colors.dart';
import '../core/aura_typography.dart';
import '../models/habit_metric.dart';

class HabitMetricCard extends StatelessWidget {
  final HabitMetric metric;
  final VoidCallback? onTap;

  const HabitMetricCard({
    super.key,
    required this.metric,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: AuraColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AuraColors.borderLight, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Badge
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: metric.bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  metric.icon,
                  color: metric.iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(height: 10),

              // Metric Label
              Text(
                metric.label,
                style: AuraTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AuraColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Metric Value
              Text(
                metric.value,
                style: AuraTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: AuraColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),

              // Unit
              Text(
                metric.unit,
                style: AuraTypography.labelSmall.copyWith(
                  color: AuraColors.textMuted,
                  fontSize: 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
