import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'lab_theme.dart';
import 'motion_source.dart';

class MotionLab extends StatefulWidget {
  const MotionLab({super.key, required this.active, this.events});
  final bool active;
  final Stream<Map<dynamic, dynamic>> Function()? events;

  @override
  State<MotionLab> createState() => _MotionLabState();
}

class _MotionLabState extends State<MotionLab> with WidgetsBindingObserver {
  StreamSubscription<Map<dynamic, dynamic>>? _subscription;
  Timer? _demoTimer;
  Timer? _timeout;
  final List<Offset3> _history = [];
  Offset3 _accel = const Offset3(0, 0, 9.81);
  Offset3 _gyro = const Offset3(0, 0, 0);
  Offset _tilt = Offset.zero;
  Offset _zero = Offset.zero;
  bool _demo = false;
  bool _paused = false;
  bool _resumed = true;
  bool _gyroSelected = false;
  bool _hasAccel = false;
  bool _hasGyro = false;
  bool _received = false;
  String? _issue;
  double _demoTime = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resumed =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    _connect();
  }

  @override
  void didUpdateWidget(MotionLab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _connect();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _connect();
  }

  void _disconnect() {
    _subscription?.cancel();
    _subscription = null;
    _timeout?.cancel();
    _demoTimer?.cancel();
  }

  void _connect() {
    _disconnect();
    if (!widget.active || !_resumed || _paused) return;
    if (_demo) {
      _demoTimer = Timer.periodic(const Duration(milliseconds: 33), (_) {
        _demoTime += .033;
        _accept(
          MotionReading(
            kind: 'gyroscope',
            x: math.cos(_demoTime) * .5,
            y: math.sin(_demoTime * .7) * .6,
            z: math.cos(_demoTime * .8) * .3,
          ),
        );
        _accept(
          MotionReading(
            kind: 'accelerometer',
            x: math.sin(_demoTime * .8) * 5,
            y: math.cos(_demoTime * .65) * 4,
            z: 8.5,
          ),
        );
      });
      return;
    }
    _received = false;
    _issue = null;
    _hasAccel = false;
    _hasGyro = false;
    _subscription = (widget.events ?? MotionSource.events)().listen(
      (map) {
        if (!mounted) return;
        if (map['kind'] == 'availability') {
          setState(() {
            _hasAccel = map['accelerometer'] == true;
            _hasGyro = map['gyroscope'] == true;
            if (!_hasAccel && !_hasGyro)
              _issue = 'Sensor gerak tidak tersedia di perangkat ini.';
          });
        } else {
          _accept(MotionReading.fromMap(map));
        }
      },
      onError: (Object error) {
        if (mounted)
          setState(() => _issue = 'Sensor belum tersedia. Coba mode demo.');
      },
    );
    _timeout = Timer(const Duration(seconds: 4), () {
      if (mounted && !_received)
        setState(
          () =>
              _issue = 'Belum ada data sensor. Coba perangkat fisik atau demo.',
        );
    });
  }

  void _accept(MotionReading reading) {
    if (!mounted) return;
    setState(() {
      _received = true;
      _issue = null;
      final value = Offset3(reading.x, reading.y, reading.z);
      if (reading.kind == 'accelerometer') {
        _hasAccel = true;
        _accel = value;
        final roll = math.atan2(
          reading.x,
          math.sqrt(reading.y * reading.y + reading.z * reading.z),
        );
        final pitch = math.atan2(
          reading.y,
          math.sqrt(reading.x * reading.x + reading.z * reading.z),
        );
        _tilt = Offset.lerp(_tilt, Offset(roll, pitch), .18)!;
      } else {
        _hasGyro = true;
        _gyro = value;
      }
      if ((_gyroSelected && reading.kind == 'gyroscope') ||
          (!_gyroSelected && reading.kind == 'accelerometer')) {
        _history.add(value);
        if (_history.length > 90) _history.removeAt(0);
      }
    });
  }

  void _setDemo(bool value) {
    setState(() {
      _demo = value;
      _history.clear();
      _tilt = Offset.zero;
      _zero = Offset.zero;
      _accel = const Offset3(0, 0, 9.81);
      _gyro = const Offset3(0, 0, 0);
      _received = false;
      _issue = null;
    });
    _connect();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = _gyroSelected ? _gyro : _accel;
    final available = _gyroSelected ? _hasGyro : _hasAccel;
    final tilt = _tilt - _zero;
    final status =
        _paused
            ? 'PAUSED'
            : _demo
            ? 'DEMO DATA'
            : _issue != null
            ? 'UNAVAILABLE'
            : !_received
            ? 'CONNECTING'
            : 'LIVE SENSOR';
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const LabHeading(
          eyebrow: 'EXPERIMENT 02 / MOTION',
          title: 'Move your phone.\nFeel the response.',
          description:
              'Miringkan perangkat dan lihat gerakanmu diterjemahkan menjadi visual.',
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
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Row(
                    children: [
                      const Text(
                        'SPATIAL VIEW',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                          letterSpacing: 1.8,
                        ),
                      ),
                      const Spacer(),
                      LabBadge(
                        status,
                        color:
                            _demo
                                ? LabStyle.yellow
                                : _issue != null
                                ? LabStyle.pink
                                : LabStyle.mint,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 270,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Positioned.fill(
                        child: CustomPaint(painter: _SpatialGridPainter()),
                      ),
                      Transform(
                        alignment: Alignment.center,
                        transform:
                            Matrix4.identity()
                              ..setEntry(3, 2, .0015)
                              ..rotateX((tilt.dy * .9).clamp(-.8, .8))
                              ..rotateY((-tilt.dx * .9).clamp(-.8, .8))
                              ..rotateZ(tilt.dx * .12),
                        child: const _MotionPhone(),
                      ),
                      Positioned(
                        left: 20,
                        bottom: 14,
                        child: Text(
                          'ROLL  ${(tilt.dx * 180 / math.pi).toStringAsFixed(1)}°',
                          style: LabStyle.mono.copyWith(
                            color: LabStyle.mint,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 20,
                        bottom: 14,
                        child: Text(
                          'PITCH  ${(tilt.dy * 180 / math.pi).toStringAsFixed(1)}°',
                          style: LabStyle.mono.copyWith(
                            color: LabStyle.pink,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  color: Colors.white.withValues(alpha: .04),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.screen_rotation_alt_rounded,
                        color: Colors.white54,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _demo
                              ? 'Simulasi gerakan • bukan pembacaan sensor'
                              : !_hasAccel && _received
                              ? 'Accelerometer tidak tersedia untuk tilt'
                              : 'Sensor tilt • smoothed movement',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed:
                            _received
                                ? () => setState(() => _zero = _tilt)
                                : null,
                        style: TextButton.styleFrom(
                          foregroundColor: LabStyle.mint,
                        ),
                        child: const Text(
                          'Center',
                          style: TextStyle(fontSize: 11),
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
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Sensor stream',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: _paused ? 'Resume motion' : 'Pause motion',
                onPressed: () {
                  setState(() => _paused = !_paused);
                  _connect();
                },
                icon: Icon(
                  _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  color: LabStyle.blue,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Accelerometer')),
              ButtonSegment(value: true, label: Text('Gyroscope')),
            ],
            selected: {_gyroSelected},
            showSelectedIcon: false,
            onSelectionChanged:
                (selection) => setState(() {
                  _gyroSelected = selection.first;
                  _history.clear();
                }),
          ),
        ),
        if (_issue != null || (!available && _received))
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Text(
              _issue ?? 'Sensor ini tidak tersedia di perangkat ini.',
              style: const TextStyle(color: LabStyle.muted, fontSize: 12),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
          child: Row(
            children: [
              LabReadout(
                label: 'X AXIS',
                value: available ? value.x.toStringAsFixed(2) : '—',
                color: const Color(0xFF138A60),
              ),
              LabReadout(
                label: 'Y AXIS',
                value: available ? value.y.toStringAsFixed(2) : '—',
                color: const Color(0xFFCA4E87),
              ),
              LabReadout(
                label: 'Z AXIS',
                value: available ? value.z.toStringAsFixed(2) : '—',
                color: LabStyle.blue,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SizedBox(
            height: 90,
            child: CustomPaint(
              painter: _TracePainter(
                List.of(_history),
                scale: _gyroSelected ? 3 : 15,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: Row(
            children: [
              Text(
                _gyroSelected
                    ? 'ANGULAR VELOCITY / rad/s'
                    : 'ACCELERATION / m/s²',
                style: LabStyle.mono.copyWith(
                  fontSize: 9,
                  color: LabStyle.muted,
                ),
              ),
              const Spacer(),
              const Text(
                'DEMO',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: LabStyle.muted,
                ),
              ),
              Switch.adaptive(
                value: _demo,
                onChanged: _setDemo,
                activeTrackColor: LabStyle.blue,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class Offset3 {
  const Offset3(this.x, this.y, this.z);
  final double x, y, z;
}

class _MotionPhone extends StatelessWidget {
  const _MotionPhone();
  @override
  Widget build(BuildContext context) => Container(
    width: 130,
    height: 210,
    decoration: BoxDecoration(
      color: const Color(0xFF283A58),
      borderRadius: BorderRadius.circular(26),
      border: Border.all(color: const Color(0xFF7794C2), width: 2),
      boxShadow: const [
        BoxShadow(
          color: Colors.black38,
          offset: Offset(12, 20),
          blurRadius: 18,
        ),
      ],
    ),
    padding: const EdgeInsets.all(7),
    child: Container(
      decoration: BoxDecoration(
        color: const Color(0xFF17243A),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 34,
            height: 6,
            decoration: BoxDecoration(
              color: LabStyle.stage,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const Spacer(),
          const Icon(Icons.explore_outlined, color: LabStyle.mint, size: 54),
          const SizedBox(height: 12),
          Text(
            'MOVE ME',
            style: LabStyle.mono.copyWith(
              color: Colors.white70,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            width: 34,
            height: 3,
            color: Colors.white24,
          ),
        ],
      ),
    ),
  );
}

class _SpatialGridPainter extends CustomPainter {
  const _SpatialGridPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final p =
        Paint()
          ..color = Colors.white.withValues(alpha: .07)
          ..strokeWidth = 1;
    final horizon = Offset(size.width / 2, size.height * .28);
    for (var i = -5; i <= 5; i++) {
      canvas.drawLine(horizon, Offset(size.width / 2 + i * 90, size.height), p);
    }
    for (var i = 0; i < 7; i++) {
      final y = size.height * .48 + i * i * 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * .85),
        width: 175,
        height: 28,
      ),
      Paint()
        ..color = LabStyle.blue.withValues(alpha: .16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_SpatialGridPainter oldDelegate) => false;
}

class _TracePainter extends CustomPainter {
  const _TracePainter(this.history, {required this.scale});
  final List<Offset3> history;
  final double scale;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = LabStyle.ink.withValues(alpha: .07);
    for (var i = 0; i <= 4; i++) {
      canvas.drawLine(
        Offset(0, size.height * i / 4),
        Offset(size.width, size.height * i / 4),
        grid,
      );
    }
    if (history.length < 2) return;
    for (var axis = 0; axis < 3; axis++) {
      final path = Path();
      for (var i = 0; i < history.length; i++) {
        final v = history[i];
        final value = [v.x, v.y, v.z][axis];
        final x = size.width * (90 - history.length + i) / 89;
        final y =
            size.height / 2 -
            (value / scale).clamp(-1.0, 1.0) * size.height * .46;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color =
              [
                const Color(0xFF138A60),
                const Color(0xFFCA4E87),
                LabStyle.blue,
              ][axis]
          ..strokeWidth = 1.8
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_TracePainter oldDelegate) => true;
}
