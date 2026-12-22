import 'package:flutter/material.dart';
import '../core/aura_colors.dart';
import '../core/aura_typography.dart';

class WeeklyCalendarStrip extends StatelessWidget {
  final int selectedDayIndex;
  final ValueChanged<int> onDaySelected;

  const WeeklyCalendarStrip({
    super.key,
    required this.selectedDayIndex,
    required this.onDaySelected,
  });

  static const List<Map<String, dynamic>> _weekDays = [
    {'day': 'Min', 'date': 18, 'completed': true},
    {'day': 'Sen', 'date': 19, 'completed': true},
    {'day': 'Sel', 'date': 20, 'completed': true},
    {'day': 'Rab', 'date': 21, 'completed': true, 'isToday': true},
    {'day': 'Kam', 'date': 22, 'completed': false},
    {'day': 'Jum', 'date': 23, 'completed': false},
    {'day': 'Sab', 'date': 24, 'completed': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AuraColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AuraColors.borderLight, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Row of Days and Connected Track
          Stack(
            alignment: Alignment.center,
            children: [
              // Connecting Timeline Line
              Positioned(
                top: 42,
                left: 18,
                right: 18,
                child: Container(
                  height: 3,
                  color: AuraColors.borderLight,
                ),
              ),

              // Days Items
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_weekDays.length, (index) {
                  final data = _weekDays[index];
                  final isSelected = selectedDayIndex == index;
                  final isCompleted = data['completed'] as bool;
                  final isToday = data['isToday'] == true;

                  return GestureDetector(
                    onTap: () => onDaySelected(index),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Day Label (Min, Sen, ...)
                        Text(
                          data['day'] as String,
                          style: AuraTypography.bodySmall.copyWith(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? AuraColors.primary
                                : AuraColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Timeline Dot Indicator
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? AuraColors.primary
                                : (isCompleted
                                    ? AuraColors.primaryLight.withValues(alpha: 0.25)
                                    : AuraColors.surfaceMuted),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : (isCompleted
                                      ? AuraColors.primary
                                      : AuraColors.border),
                              width: isSelected ? 2.5 : 1.5,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AuraColors.primary.withValues(alpha: 0.4),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: isCompleted
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 13,
                                    color: isSelected
                                        ? Colors.white
                                        : AuraColors.primary,
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Date Number
                        Text(
                          "${data['date']}",
                          style: AuraTypography.labelSmall.copyWith(
                            fontSize: 12,
                            fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                            color: isToday
                                ? AuraColors.textPrimary
                                : AuraColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: AuraColors.borderLight, height: 1),
          const SizedBox(height: 10),

          // Completion Summary Subtitle
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AuraColors.exerciseAccent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                "4 dari 6 kebiasaan tercapai hari ini",
                style: AuraTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: AuraColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
