import 'package:flutter/services.dart';

class MotionReading {
  const MotionReading({
    required this.kind,
    required this.x,
    required this.y,
    required this.z,
  });
  final String kind;
  final double x;
  final double y;
  final double z;

  factory MotionReading.fromMap(Map<dynamic, dynamic> map) => MotionReading(
    kind: map['kind'] as String,
    x: (map['x'] as num).toDouble(),
    y: (map['y'] as num).toDouble(),
    z: (map['z'] as num).toDouble(),
  );
}

abstract final class MotionSource {
  static const _channel = EventChannel('com.naltech.project_clone/motion_lab');

  /// Platform streams are opened only while Motion Lab is visible and resumed.
  static Stream<Map<dynamic, dynamic>> events() => _channel
      .receiveBroadcastStream()
      .map((event) => Map<dynamic, dynamic>.from(event as Map));
}
