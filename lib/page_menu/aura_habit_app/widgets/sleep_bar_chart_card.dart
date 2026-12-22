import 'package:flutter/material.dart';
import '../core/aura_colors.dart';
import '../core/aura_typography.dart';
import '../models/habit_metric.dart';

class SleepBarChartCard extends StatelessWidget {
  final List<DailySleepRecord> records;

  const SleepBarChartCard({
    super.key,
    required this.records,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AuraColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AuraColors.borderLight, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Waktu Tidur",
                style: AuraTypography.titleMedium.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AuraColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Bar Chart Row
          SizedBox(
            height: 70,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: records.map((record) {
                const maxHours = 10.0;
                final heightFactor = (record.hours / maxHours).clamp(0.15, 1.0);

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Bar
                    Container(
                      width: 14,
                      height: 50 * heightFactor,
                      decoration: BoxDecoration(
                        color: record.isHighlight
                            ? const Color(0xFFF97316)
                            : const Color(0xFFFED7AA),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Day Initial
                    Text(
                      record.dayName,
                      style: AuraTypography.labelSmall.copyWith(
                        fontSize: 10,
                        fontWeight: record.isHighlight
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: record.isHighlight
                            ? AuraColors.textPrimary
                            : AuraColors.textMuted,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class WorkoutRadialCard extends StatelessWidget {
  final double progress;
  final String hoursToday;

  const WorkoutRadialCard({
    super.key,
    required this.progress,
    required this.hoursToday,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AuraColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AuraColors.borderLight, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with grid dots icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Aktivitas Fisik",
                style: AuraTypography.titleMedium.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Icon(
                Icons.grid_view_rounded,
                size: 16,
                color: AuraColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Circular Ring with Bike/Run Icon
          Row(
            children: [
              SizedBox(
                width: 50,
                height: 50,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 4.5,
                      backgroundColor: AuraColors.exerciseBg,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AuraColors.exerciseAccent,
                      ),
                      strokeCap: StrokeCap.round,
                    ),
                    const Icon(
                      Icons.directions_bike_rounded,
                      size: 20,
                      color: AuraColors.exerciseAccent,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Summary Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Durasi Hari Ini",
                      style: AuraTypography.bodySmall.copyWith(
                        fontSize: 11,
                        color: AuraColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hoursToday,
                      style: AuraTypography.titleMedium.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AuraColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
