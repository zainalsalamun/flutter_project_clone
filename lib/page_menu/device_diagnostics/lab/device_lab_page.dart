import 'package:flutter/material.dart';
import 'lab_theme.dart';
import 'motion_lab.dart';
import 'scan_experience.dart';
import 'touch_playground.dart';

class DeviceLabPage extends StatefulWidget {
  const DeviceLabPage({
    super.key,
    this.initialTab = 0,
    this.capture,
    this.motionEvents,
  });
  final int initialTab;
  final Future<LabScanSnapshot> Function()? capture;
  final Stream<Map<dynamic, dynamic>> Function()? motionEvents;

  @override
  State<DeviceLabPage> createState() => _DeviceLabPageState();
}

class _DeviceLabPageState extends State<DeviceLabPage> {
  late int _tab;
  final Set<int> _visited = {};
  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab.clamp(0, 2);
    _visited.add(_tab);
  }

  void _select(int index) => setState(() {
    _tab = index;
    _visited.add(index);
  });

  @override
  Widget build(BuildContext context) => Theme(
    data: LabStyle.theme,
    child: Scaffold(
      backgroundColor: LabStyle.paper,
      appBar: AppBar(
        backgroundColor: LabStyle.paper,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back to diagnostics',
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_rounded, color: LabStyle.ink),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            const Text(
              'DEVICE',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: LabStyle.ink,
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Text(
                'LAB',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Center(
              child: Text(
                '0${_tab + 1} / 03',
                style: LabStyle.mono.copyWith(
                  color: LabStyle.muted,
                  fontSize: 11,
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          for (var i = 0; i < 3; i++)
            TickerMode(
              enabled: _tab == i,
              child:
                  !_visited.contains(i)
                      ? const SizedBox.shrink()
                      : switch (i) {
                        0 => ScanExperience(
                          capture: widget.capture,
                          onExplore: () => _select(1),
                        ),
                        1 => MotionLab(
                          active: _tab == 1,
                          events: widget.motionEvents,
                        ),
                        _ => TouchPlayground(active: _tab == 2),
                      },
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE4E7ED)),
            ),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Semantics(
                      selected: _tab == i,
                      button: true,
                      child: InkWell(
                        key: ValueKey('lab-tab-$i'),
                        borderRadius: BorderRadius.circular(19),
                        onTap: () => _select(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            color:
                                _tab == i ? LabStyle.blue : Colors.transparent,
                            borderRadius: BorderRadius.circular(19),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                [
                                  Icons.radar_rounded,
                                  Icons.screen_rotation_alt_rounded,
                                  Icons.touch_app_outlined,
                                ][i],
                                size: 18,
                                color:
                                    _tab == i ? Colors.white : LabStyle.muted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                ['Scan', 'Motion', 'Touch'][i],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      _tab == i ? Colors.white : LabStyle.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class DeviceLabEntry extends StatelessWidget {
  const DeviceLabEntry({super.key});
  @override
  Widget build(BuildContext context) => Material(
    color: LabStyle.stage,
    borderRadius: BorderRadius.circular(24),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap:
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const DeviceLabPage()),
          ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                LabBadge('INTERACTIVE DEVICE LAB'),
                Spacer(),
                Icon(Icons.north_east_rounded, color: LabStyle.mint, size: 21),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Less reading.\nMore exploring.',
              style: TextStyle(
                fontSize: 28,
                height: 1.1,
                letterSpacing: -.7,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Kenali hardware lewat gerakan & sentuhan.',
              style: TextStyle(color: Colors.white60, fontSize: 12),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                for (final item in [
                  (Icons.radar_rounded, 'Scan'),
                  (Icons.screen_rotation_alt_rounded, 'Motion'),
                  (Icons.touch_app_outlined, 'Touch'),
                ]) ...[
                  Icon(item.$1, color: LabStyle.mint, size: 16),
                  const SizedBox(width: 5),
                  Text(
                    item.$2,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  const SizedBox(width: 18),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
