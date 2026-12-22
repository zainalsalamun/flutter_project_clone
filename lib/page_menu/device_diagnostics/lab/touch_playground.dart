import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'lab_theme.dart';

class TouchPlayground extends StatefulWidget {
  const TouchPlayground({super.key, required this.active});
  final bool active;
  @override
  State<TouchPlayground> createState() => _TouchPlaygroundState();
}

class _TouchPlaygroundState extends State<TouchPlayground>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  final Stopwatch _clock = Stopwatch()..start();
  final Map<int, _Contact> _contacts = {};
  final List<_TouchMark> _marks = [];
  final Set<int> _coverage = {};
  int _touches = 0;
  int _peak = 0;
  bool _haptics = false;
  bool _trails = true;

  double get _now => _clock.elapsedMilliseconds / 1000;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker((_) {
      final now = _now;
      setState(() => _marks.removeWhere((mark) => now - mark.time > .8));
      if (_marks.isEmpty && _contacts.isEmpty) _ticker.stop();
    });
  }

  @override
  void didUpdateWidget(TouchPlayground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active) _release();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) setState(_release);
  }

  void _release() {
    _contacts.clear();
    _marks.clear();
    _ticker.stop();
  }

  void _reset() => setState(() {
    _release();
    _touches = 0;
    _peak = 0;
    _coverage.clear();
  });

  void _mark(Offset point, Size size, Color color, {Offset? previous}) {
    if (size.isEmpty) return;
    final end = Offset(
      point.dx.clamp(0, size.width - .01),
      point.dy.clamp(0, size.height - .01),
    );
    final steps =
        previous == null
            ? 1
            : math.max(1, ((end - previous).distance / 8).ceil());
    for (var i = 1; i <= steps; i++) {
      final sample =
          previous == null ? end : Offset.lerp(previous, end, i / steps)!;
      final col = (sample.dx / size.width * 12).floor().clamp(0, 11);
      final row = (sample.dy / size.height * 16).floor().clamp(0, 15);
      _coverage.add(row * 12 + col);
    }
    _marks.add(_TouchMark(end, _now, color));
    if (_marks.length > 500) _marks.removeRange(0, _marks.length - 500);
    if (!_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _clock.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.only(bottom: 24),
    children: [
      const LabHeading(
        eyebrow: 'EXPERIMENT 03 / TOUCH',
        title: 'A canvas for\nevery fingertip.',
        description:
            'Sentuh, geser, lalu coba beberapa jari sekaligus. Setiap sentuhan punya warnanya sendiri.',
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: LabStyle.stage,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                child: Row(
                  children: [
                    const Text(
                      'TOUCH SURFACE',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                        letterSpacing: 1.8,
                      ),
                    ),
                    const Spacer(),
                    LabBadge(
                      _contacts.isEmpty
                          ? 'READY'
                          : '${_contacts.length} ACTIVE',
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 340,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = constraints.biggest;
                    return RawGestureDetector(
                      gestures: {
                        EagerGestureRecognizer:
                            GestureRecognizerFactoryWithHandlers<
                              EagerGestureRecognizer
                            >(() => EagerGestureRecognizer(), (_) {}),
                      },
                      child: Listener(
                        key: const ValueKey('touch-surface'),
                        behavior: HitTestBehavior.opaque,
                        onPointerDown: (event) {
                          if (!widget.active) return;
                          if (_haptics) HapticFeedback.selectionClick();
                          setState(() {
                            final color =
                                [
                                  LabStyle.mint,
                                  LabStyle.pink,
                                  LabStyle.yellow,
                                  const Color(0xFF8CA8FF),
                                  const Color(0xFFAE94FF),
                                ][_touches % 5];
                            _touches++;
                            _contacts[event.pointer] = _Contact(
                              event.localPosition,
                              color,
                              _touches,
                            );
                            _peak = math.max(_peak, _contacts.length);
                            _mark(event.localPosition, size, color);
                          });
                        },
                        onPointerMove: (event) {
                          final contact = _contacts[event.pointer];
                          if (contact == null) return;
                          setState(() {
                            _mark(
                              event.localPosition,
                              size,
                              contact.color,
                              previous: contact.position,
                            );
                            contact.position = Offset(
                              event.localPosition.dx.clamp(0, size.width),
                              event.localPosition.dy.clamp(0, size.height),
                            );
                          });
                        },
                        onPointerUp:
                            (event) =>
                                setState(() => _contacts.remove(event.pointer)),
                        onPointerCancel:
                            (event) =>
                                setState(() => _contacts.remove(event.pointer)),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _contacts.isEmpty
                                        ? '✳'
                                        : '${_contacts.length}'.padLeft(2, '0'),
                                    style: LabStyle.mono.copyWith(
                                      fontSize: 106,
                                      height: 1.1,
                                      color: Colors.white.withValues(
                                        alpha: .07,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _contacts.isEmpty
                                        ? 'MAKE YOUR MARK'
                                        : 'SIMULTANEOUS TOUCHES',
                                    style: const TextStyle(
                                      color: Colors.white24,
                                      fontSize: 9,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            RepaintBoundary(
                              child: CustomPaint(
                                painter: _TouchPainter(
                                  contacts: _contacts.values.toList(),
                                  marks: List.of(_marks),
                                  now: _now,
                                  trails: _trails,
                                  coverage: Set.of(_coverage),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 13,
                ),
                color: Colors.white.withValues(alpha: .04),
                child: Row(
                  children: [
                    const Icon(
                      Icons.touch_app_outlined,
                      color: Colors.white54,
                      size: 15,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Drag to paint • lift to release',
                        style: TextStyle(color: Colors.white54, fontSize: 10),
                      ),
                    ),
                    Text(
                      '${(_coverage.length / 192 * 100).round()}% EXPLORED',
                      style: LabStyle.mono.copyWith(
                        color: LabStyle.mint,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: Row(
          children: [
            LabReadout(
              label: 'ACTIVE',
              value: '${_contacts.length}'.padLeft(2, '0'),
              color: LabStyle.blue,
            ),
            LabReadout(label: 'PEAK FINGERS', value: '$_peak'.padLeft(2, '0')),
            LabReadout(
              label: 'TOTAL TOUCHES',
              value: '$_touches'.padLeft(2, '0'),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            ChoiceChip(
              label: const Text('Trails'),
              selected: _trails,
              onSelected: (_) => setState(() => _trails = true),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Ripples'),
              selected: !_trails,
              onSelected: (_) => setState(() => _trails = false),
            ),
            const Spacer(),
            IconButton(
              tooltip: 'Reset canvas',
              onPressed: _reset,
              icon: const Icon(Icons.restart_alt_rounded, color: LabStyle.blue),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
        child: Row(
          children: [
            const Icon(
              Icons.vibration_rounded,
              size: 17,
              color: LabStyle.muted,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('Haptic feedback', style: TextStyle(fontSize: 13)),
            ),
            Switch.adaptive(
              value: _haptics,
              onChanged: (value) => setState(() => _haptics = value),
              activeTrackColor: LabStyle.blue,
            ),
          ],
        ),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Text(
          'Coverage dihitung hanya pada area kanvas. Jumlah sentuhan mengikuti dukungan layar perangkat.',
          style: TextStyle(color: LabStyle.muted, fontSize: 11, height: 1.5),
        ),
      ),
    ],
  );
}

class _Contact {
  _Contact(this.position, this.color, this.number);
  Offset position;
  final Color color;
  final int number;
}

class _TouchMark {
  const _TouchMark(this.position, this.time, this.color);
  final Offset position;
  final double time;
  final Color color;
}

class _TouchPainter extends CustomPainter {
  const _TouchPainter({
    required this.contacts,
    required this.marks,
    required this.now,
    required this.trails,
    required this.coverage,
  });
  final List<_Contact> contacts;
  final List<_TouchMark> marks;
  final Set<int> coverage;
  final double now;
  final bool trails;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    for (var row = 0; row < 16; row++) {
      for (var col = 0; col < 12; col++) {
        final point = Offset(
          (col + .5) * size.width / 12,
          (row + .5) * size.height / 16,
        );
        canvas.drawCircle(
          point,
          1,
          Paint()
            ..color =
                coverage.contains(row * 12 + col)
                    ? LabStyle.mint.withValues(alpha: .4)
                    : Colors.white12,
        );
      }
    }
    for (var i = 0; i < marks.length; i++) {
      final mark = marks[i];
      final age = ((now - mark.time) / .8).clamp(0.0, 1.0);
      if (trails) {
        canvas.drawCircle(
          mark.position,
          3 + (1 - age) * 8,
          Paint()..color = mark.color.withValues(alpha: (1 - age) * .35),
        );
      } else if (i % 5 == 0) {
        canvas.drawCircle(
          mark.position,
          12 + age * 55,
          Paint()
            ..color = mark.color.withValues(alpha: (1 - age) * .6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
    for (final contact in contacts) {
      final pos = contact.position;
      final paint =
          Paint()
            ..color = contact.color.withValues(alpha: .18)
            ..strokeWidth = 1;
      canvas.drawLine(Offset(0, pos.dy), Offset(size.width, pos.dy), paint);
      canvas.drawLine(Offset(pos.dx, 0), Offset(pos.dx, size.height), paint);
      canvas.drawCircle(
        pos,
        44,
        Paint()..color = contact.color.withValues(alpha: .08),
      );
      canvas.drawCircle(
        pos,
        31,
        Paint()
          ..color = contact.color
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke,
      );
      canvas.drawCircle(
        pos,
        22,
        Paint()..color = contact.color.withValues(alpha: .23),
      );
      canvas.drawCircle(pos, 4, Paint()..color = contact.color);
      final label = TextPainter(
        text: TextSpan(
          text: '#${contact.number}  ${pos.dx.round()}, ${pos.dy.round()}',
          style: LabStyle.mono.copyWith(color: contact.color, fontSize: 9),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(
        canvas,
        Offset(
          (pos.dx - label.width / 2).clamp(
            4.0,
            math.max(4, size.width - label.width - 4),
          ),
          (pos.dy - 52).clamp(4.0, size.height - 16),
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_TouchPainter oldDelegate) => true;
}
