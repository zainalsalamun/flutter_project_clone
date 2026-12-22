import 'package:flutter/material.dart';

class FixlyServiceIntro {
  const FixlyServiceIntro({
    required this.titleTop,
    required this.titleAccent,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final String titleTop;
  final String titleAccent;
  final String subtitle;
  final IconData icon;
  final Color accent;
}

class FixlyServiceCategory {
  const FixlyServiceCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.jobs,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<String> jobs;
}
