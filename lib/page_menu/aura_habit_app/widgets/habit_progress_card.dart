import 'package:flutter/material.dart';
import '../core/aura_colors.dart';
import '../core/aura_typography.dart';
import 'aura_companion_orb.dart';

class HabitProgressCard extends StatelessWidget {
  final int completedCount;
  final int totalCount;
  final String nextHabitTitle;
  final VoidCallback? onNextTap;

  const HabitProgressCard({
    super.key,
    required this.completedCount,
    required this.totalCount,
    required this.nextHabitTitle,
    this.onNextTap,
  });

  @override
  Widget build(BuildContext context) {
    final remainingCount = (totalCount - completedCount).clamp(0, totalCount);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AuraColors.darkCardStart,
            AuraColors.darkCardEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AuraColors.darkCardStart.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Mini Companion Visual
          const SizedBox(
            width: 76,
            height: 76,
            child: AuraCompanionOrb(
              size: 76,
              showOrbitingIcons: false,
            ),
          ),
          const SizedBox(width: 16),

          // Right: Content Information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Progres Hari Ini",
                      style: AuraTypography.titleMedium.copyWith(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      "$completedCount/$totalCount",
                      style: AuraTypography.labelLarge.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Segmented Progress Bar
                Row(
                  children: List.generate(totalCount, (index) {
                    final isFilled = index < completedCount;
                    return Expanded(
                      child: Container(
                        height: 6,
                        margin: EdgeInsets.only(
                          right: index < totalCount - 1 ? 4 : 0,
                        ),
                        decoration: BoxDecoration(
                          color: isFilled
                              ? const Color(0xFFFB923C)
                              : Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: isFilled
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFFFB923C).withValues(alpha: 0.4),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),

                // Bottom Quick Pills
                Row(
                  children: [
                    // Remaining Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        "$remainingCount tersisa",
                        style: AuraTypography.labelSmall.copyWith(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Next Habit Pill
                    Expanded(
                      child: GestureDetector(
                        onTap: onNextTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AuraColors.primary.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            "Lanjut: $nextHabitTitle",
                            style: AuraTypography.labelSmall.copyWith(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
