import 'package:flutter/material.dart';

abstract final class LabStyle {
  static const paper = Color(0xFFF3F4F7);
  static const ink = Color(0xFF111827);
  static const muted = Color(0xFF788394);
  static const stage = Color(0xFF101826);
  static const blue = Color(0xFF456BFF);
  static const mint = Color(0xFF9DF5CA);
  static const pink = Color(0xFFFF90C2);
  static const yellow = Color(0xFFF5D982);

  static const mono = TextStyle(
    fontFamily: 'monospace',
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: paper,
    colorScheme: ColorScheme.fromSeed(seedColor: blue),
    textTheme: ThemeData.light().textTheme.apply(
      bodyColor: ink,
      displayColor: ink,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: blue,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
  );
}

class LabHeading extends StatelessWidget {
  const LabHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
  });
  final String eyebrow;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 12, 24, 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: LabStyle.mono.copyWith(
            color: LabStyle.blue,
            fontSize: 10,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 36,
            height: 1.08,
            letterSpacing: -1.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          description,
          style: const TextStyle(
            color: LabStyle.muted,
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    ),
  );
}

class LabBadge extends StatelessWidget {
  const LabBadge(this.label, {super.key, this.color = LabStyle.mint});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: LabStyle.mono.copyWith(
            fontSize: 9,
            color: color,
            fontWeight: FontWeight.bold,
            letterSpacing: .5,
          ),
        ),
      ],
    ),
  );
}

class LabReadout extends StatelessWidget {
  const LabReadout({
    super.key,
    required this.label,
    required this.value,
    this.color = LabStyle.ink,
  });
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: LabStyle.muted,
            fontSize: 10,
            letterSpacing: .5,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: LabStyle.mono.copyWith(
            color: color,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}
