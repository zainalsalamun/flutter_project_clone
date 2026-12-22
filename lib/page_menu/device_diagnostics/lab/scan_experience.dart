import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'lab_theme.dart';

class LabScanSnapshot {
  const LabScanSnapshot({
    required this.model,
    required this.battery,
    required this.freeRam,
    required this.freeStorage,
    required this.sensors,
    required this.refreshRate,
  });
  final String model;
  final int? battery;
  final int? freeRam;
  final int? freeStorage;
  final int? sensors;
  final num? refreshRate;

  static Future<LabScanSnapshot> capture() async {
    const channel = MethodChannel(
      'com.naltech.project_clone/device_diagnostics',
    );
    final map = await channel.invokeMapMethod<String, dynamic>(
      'getDeviceDiagnostics',
    );
    if (map == null || map.isEmpty) throw StateError('No hardware response');
    return LabScanSnapshot(
      model: map['model']?.toString() ?? 'Device',
      battery: (map['level'] as num?)?.toInt(),
      freeRam: (map['availableRamBytes'] as num?)?.toInt(),
      freeStorage: (map['availableStorageBytes'] as num?)?.toInt(),
      sensors: (map['totalSensorsCount'] as num?)?.toInt(),
      refreshRate: map['refreshRate'] as num?,
    );
  }
}

class ScanExperience extends StatefulWidget {
  const ScanExperience({super.key, this.capture, required this.onExplore});
  final Future<LabScanSnapshot> Function()? capture;
  final VoidCallback onExplore;
  @override
  State<ScanExperience> createState() => _ScanExperienceState();
}

class _ScanExperienceState extends State<ScanExperience>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;
  LabScanSnapshot? _result;
  bool _scanning = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scan();
    });
  }

  Future<void> _scan() async {
    if (_scanning) return;
    setState(() {
      _scanning = true;
      _result = null;
      _error = null;
    });
    _progress.value = 0;
    try {
      final values = await Future.wait<Object?>([
        (widget.capture ?? LabScanSnapshot.capture)().timeout(
          const Duration(seconds: 12),
        ),
        _progress
            .animateTo(
              .9,
              duration:
                  MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 2800),
              curve: Curves.easeInOutCubic,
            )
            .orCancel,
      ]);
      if (!mounted) return;
      final snapshot = values.first as LabScanSnapshot;
      await _progress
          .animateTo(1, duration: const Duration(milliseconds: 350))
          .orCancel;
      if (mounted) setState(() => _result = snapshot);
    } on TickerCanceled {
      return;
    } catch (_) {
      if (mounted)
        setState(
          () =>
              _error =
                  'Scan hardware belum tersedia. Coba Android dengan build terbaru. Motion dan Touch tetap bisa dibuka.',
        );
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  String _memory(int? bytes) =>
      bytes == null
          ? 'N/A'
          : bytes >= 1073741824
          ? '${(bytes / 1073741824).toStringAsFixed(1)} GB'
          : '${(bytes / 1048576).round()} MB';

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.only(bottom: 28),
    children: [
      const LabHeading(
        eyebrow: 'EXPERIMENT 01 / DISCOVER',
        title: 'Meet the device\nin your hands.',
        description:
            'Satu scan untuk mengenal hardware. Lalu jelajahi gerakan dan sentuhan secara langsung.',
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: AnimatedBuilder(
          animation: _progress,
          builder:
              (context, _) => Container(
                decoration: BoxDecoration(
                  color: LabStyle.stage,
                  borderRadius: BorderRadius.circular(28),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                      child: Row(
                        children: [
                          Text(
                            'HARDWARE DISCOVERY',
                            style: LabStyle.mono.copyWith(
                              color: Colors.white54,
                              fontSize: 9,
                              letterSpacing: 1.3,
                            ),
                          ),
                          const Spacer(),
                          LabBadge(
                            _error != null
                                ? 'UNAVAILABLE'
                                : _scanning
                                ? 'SCANNING'
                                : _result != null
                                ? 'CAPTURED'
                                : 'READY',
                            color:
                                _error != null ? LabStyle.pink : LabStyle.mint,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 275,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _ScannerPainter(
                                progress: _progress.value,
                                complete: _result != null,
                                failed: _error != null,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 20,
                            bottom: 18,
                            child: Text(
                              _result != null
                                  ? 'SNAPSHOT\nCAPTURED'
                                  : _error != null
                                  ? 'NO HARDWARE\nRESPONSE'
                                  : 'READING\nDEVICE DATA',
                              style: LabStyle.mono.copyWith(
                                color: Colors.white54,
                                fontSize: 9,
                                height: 1.7,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 20,
                            bottom: 14,
                            child: Text(
                              _error != null
                                  ? '—'
                                  : '${(_progress.value * 100).floor()}%',
                              style: LabStyle.mono.copyWith(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ClipRRect(
                      child: LinearProgressIndicator(
                        value: _progress.value,
                        minHeight: 3,
                        backgroundColor: Colors.white10,
                        color: _error != null ? LabStyle.pink : LabStyle.mint,
                      ),
                    ),
                  ],
                ),
              ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child:
              _error != null
                  ? Column(
                    key: const ValueKey('scan-error'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hardware belum terbaca',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: LabStyle.muted,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  )
                  : _result != null
                  ? Column(
                    key: const ValueKey('scan-results'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your device, decoded.',
                        style: TextStyle(
                          fontSize: 23,
                          letterSpacing: -.6,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _result!.model,
                        style: LabStyle.mono.copyWith(
                          color: LabStyle.muted,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          LabReadout(
                            label: 'BATTERY',
                            value:
                                _result!.battery == null
                                    ? 'N/A'
                                    : '${_result!.battery}%',
                          ),
                          LabReadout(
                            label: 'FREE RAM',
                            value: _memory(_result!.freeRam),
                          ),
                          LabReadout(
                            label: 'FREE SPACE',
                            value: _memory(_result!.freeStorage),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '${_result!.sensors ?? 'N/A'} sensors detected  /  ${_result!.refreshRate?.round() ?? 'N/A'} Hz display',
                        style: LabStyle.mono.copyWith(
                          color: LabStyle.blue,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Snapshot informasi perangkat, bukan sertifikasi kesehatan hardware.',
                        style: TextStyle(
                          color: LabStyle.muted,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ],
                  )
                  : const _ScanningSteps(),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed:
                    _scanning
                        ? null
                        : _result != null
                        ? widget.onExplore
                        : _scan,
                icon: Icon(
                  _result != null
                      ? Icons.arrow_forward_rounded
                      : Icons.radar_rounded,
                  size: 19,
                ),
                label: Text(
                  _scanning
                      ? 'Discovering…'
                      : _result != null
                      ? 'Try Motion Lab'
                      : 'Retry scan',
                ),
              ),
            ),
            if (_result != null) ...[
              const SizedBox(width: 10),
              IconButton.filledTonal(
                tooltip: 'Scan again',
                onPressed: _scan,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _ScanningSteps extends StatelessWidget {
  const _ScanningSteps();
  @override
  Widget build(BuildContext context) => const Column(
    key: ValueKey('scan-pending'),
    children: [
      _ScanStep(
        Icons.memory_rounded,
        'Hardware & memory',
        'Membaca informasi sistem',
      ),
      SizedBox(height: 18),
      _ScanStep(
        Icons.battery_charging_full_rounded,
        'Battery & storage',
        'Meminta snapshot perangkat',
      ),
      SizedBox(height: 18),
      _ScanStep(
        Icons.sensors_rounded,
        'Sensors & display',
        'Memeriksa ketersediaan hardware',
      ),
    ],
  );
}

class _ScanStep extends StatelessWidget {
  const _ScanStep(this.icon, this.title, this.subtitle);
  final IconData icon;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 21, color: LabStyle.blue),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 10, color: LabStyle.muted),
            ),
          ],
        ),
      ),
      const SizedBox(
        width: 8,
        height: 8,
        child: CircularProgressIndicator(strokeWidth: 1),
      ),
    ],
  );
}

class _ScannerPainter extends CustomPainter {
  const _ScannerPainter({
    required this.progress,
    required this.complete,
    required this.failed,
  });
  final double progress;
  final bool complete, failed;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .46);
    final color = failed ? LabStyle.pink : LabStyle.mint;
    final grid =
        Paint()
          ..color = Colors.white.withValues(alpha: .05)
          ..strokeWidth = 1;
    for (double x = 18; x < size.width; x += 24) {
      for (double y = 12; y < size.height; y += 24) {
        canvas.drawCircle(Offset(x, y), .8, grid);
      }
    }
    final rect = Rect.fromCenter(center: center, width: 108, height: 196);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.shift(const Offset(5, 4)),
        const Radius.circular(21),
      ),
      Paint()..color = const Color(0xFF25364F),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(21)),
      Paint()..color = const Color(0xFF162238),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(21)),
      Paint()
        ..color = Colors.white38
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center.translate(0, -85), width: 30, height: 5),
        const Radius.circular(8),
      ),
      Paint()..color = Colors.white24,
    );
    final chip = Rect.fromCenter(center: center, width: 42, height: 48);
    canvas.drawRRect(
      RRect.fromRectAndRadius(chip, const Radius.circular(8)),
      Paint()..color = color.withValues(alpha: .08),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(chip, const Radius.circular(8)),
      Paint()
        ..color = color.withValues(alpha: .6)
        ..style = PaintingStyle.stroke,
    );
    for (var i = 0; i < 4; i++) {
      final y = chip.top + 9 + i * 10;
      for (final direction in [-1, 1]) {
        final x = center.dx + direction * 21;
        final path =
            Path()
              ..moveTo(x, y)
              ..lineTo(x + direction * 10, y)
              ..lineTo(x + direction * 10, y + (i - 1.5) * 9)
              ..lineTo(x + direction * 26, y + (i - 1.5) * 9);
        canvas.drawPath(
          path,
          Paint()
            ..color = color.withValues(alpha: .4)
            ..style = PaintingStyle.stroke,
        );
      }
    }
    if (!complete && !failed) {
      final y =
          rect.top +
          16 +
          (rect.height - 32) *
              ((math.sin(progress * math.pi * 3 - math.pi / 2) + 1) / 2);
      canvas.save();
      canvas.clipRRect(
        RRect.fromRectAndRadius(rect.deflate(2), const Radius.circular(19)),
      );
      canvas.drawRect(
        Rect.fromLTRB(rect.left, y - 42, rect.right, y),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0), color.withValues(alpha: .22)],
          ).createShader(Rect.fromLTRB(rect.left, y - 42, rect.right, y)),
      );
      canvas.drawLine(
        Offset(rect.left, y),
        Offset(rect.right, y),
        Paint()
          ..color = color
          ..strokeWidth = 2,
      );
      canvas.restore();
    }
    if (complete) {
      final path =
          Path()
            ..moveTo(center.dx - 10, center.dy)
            ..lineTo(center.dx - 3, center.dy + 7)
            ..lineTo(center.dx + 11, center.dy - 8);
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
    }
    final corners =
        Paint()
          ..color = color.withValues(alpha: .65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
    final bounds = rect.inflate(19);
    for (final x in [-1, 1]) {
      for (final y in [-1, 1]) {
        final p = Offset(
          center.dx + x * bounds.width / 2,
          center.dy + y * bounds.height / 2,
        );
        canvas.drawPath(
          Path()
            ..moveTo(p.dx - x * 12, p.dy)
            ..lineTo(p.dx, p.dy)
            ..lineTo(p.dx, p.dy - y * 12),
          corners,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ScannerPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.complete != complete ||
      oldDelegate.failed != failed;
}
