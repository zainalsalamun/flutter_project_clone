import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/fixly_models.dart';

class FixlyOnboardingPage extends StatelessWidget {
  const FixlyOnboardingPage({
    super.key,
    required this.pageController,
    required this.floatAnimation,
    required this.intros,
    required this.pageIndex,
    required this.onPageChanged,
    required this.onSkip,
    required this.onNext,
  });

  final PageController pageController;
  final Animation<double> floatAnimation;
  final List<FixlyServiceIntro> intros;
  final int pageIndex;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final active = intros[pageIndex];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  color: const Color(0xFF1F2937),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFF3F6FB),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onSkip,
                  child: const Text(
                    'Skip',
                    style: TextStyle(
                      color: Color(0xFF9AA4B2),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: PageView.builder(
                controller: pageController,
                physics: const BouncingScrollPhysics(),
                itemCount: intros.length,
                onPageChanged: onPageChanged,
                itemBuilder: (context, index) {
                  final item = intros[index];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 40),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 380),
                        child: RichText(
                          key: ValueKey(item.titleAccent),
                          text: TextSpan(
                            style: const TextStyle(
                              color: Color(0xFF273142),
                              fontSize: 30,
                              height: 1.12,
                              fontWeight: FontWeight.w800,
                            ),
                            children: [
                              TextSpan(text: '${item.titleTop}\n'),
                              TextSpan(
                                text: item.titleAccent,
                                style: TextStyle(color: item.accent),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 13),
                      Text(
                        item.subtitle,
                        style: const TextStyle(
                          color: Color(0xFFB4BDCB),
                          fontSize: 14,
                          height: 1.45,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Center(
                        child: _HeroWorkerScene(
                          animation: floatAnimation,
                          accent: item.accent,
                          icon: item.icon,
                        ),
                      ),
                      const Spacer(),
                    ],
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < intros.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    width: i == pageIndex ? 24 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color:
                          i == pageIndex
                              ? active.accent
                              : const Color(0xFFE1E7F0),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 58),
                backgroundColor: active.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              child: Text(
                pageIndex == intros.length - 1 ? 'Get Started  ->' : 'Next  ->',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroWorkerScene extends StatelessWidget {
  const _HeroWorkerScene({
    required this.animation,
    required this.accent,
    required this.icon,
  });

  final Animation<double> animation;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final wave = math.sin(animation.value * math.pi);
        return SizedBox(
          width: 300,
          height: 310,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                bottom: 24,
                child: Container(
                  width: 180,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              _FloatingBubble(
                top: 58 - wave * 10,
                left: 16,
                color: const Color(0xFF45C8F1),
                icon: Icons.water_drop_rounded,
              ),
              _FloatingBubble(
                top: 80 + wave * 8,
                right: 18,
                color: const Color(0xFFFFB703),
                icon: Icons.format_paint_rounded,
              ),
              _FloatingBubble(
                bottom: 70 + wave * 8,
                left: 34,
                color: const Color(0xFF18C7A6),
                icon: Icons.cleaning_services_rounded,
              ),
              _FloatingBubble(
                bottom: 82 - wave * 10,
                right: 22,
                color: accent,
                icon: icon,
              ),
              Transform.translate(
                offset: Offset(0, -wave * 9),
                child: CustomPaint(
                  size: const Size(220, 260),
                  painter: _WorkerPainter(accent: accent),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FloatingBubble extends StatelessWidget {
  const _FloatingBubble({
    this.top,
    this.left,
    this.right,
    this.bottom,
    required this.color,
    required this.icon,
  });

  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.16),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}

class _WorkerPainter extends CustomPainter {
  const _WorkerPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final skin = Paint()..color = const Color(0xFFF5BA82);
    final hair = Paint()..color = const Color(0xFF4A2A19);
    final white = Paint()..color = Colors.white;
    final blue = Paint()..color = const Color(0xFF2F6BFF);
    final dark = Paint()..color = const Color(0xFF273142);
    final shoe = Paint()..color = const Color(0xFF65432C);
    final tool = Paint()..color = const Color(0xFF2B5FBA);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.93),
        width: 122,
        height: 20,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.08),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.38, size.height * 0.42, 54, 78),
        const Radius.circular(20),
      ),
      white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.36, size.height * 0.52, 62, 82),
        const Radius.circular(16),
      ),
      blue,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.33, size.height * 0.78, 26, 42),
        const Radius.circular(10),
      ),
      blue,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.53, size.height * 0.78, 26, 42),
        const Radius.circular(10),
      ),
      blue,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.29, size.height * 0.91, 42, 14),
        const Radius.circular(8),
      ),
      shoe,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.53, size.height * 0.91, 42, 14),
        const Radius.circular(8),
      ),
      shoe,
    );

    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.28), 39, skin);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.25),
        width: 84,
        height: 64,
      ),
      math.pi,
      math.pi,
      false,
      hair..strokeWidth = 22,
    );
    canvas.drawCircle(Offset(size.width * 0.44, size.height * 0.28), 3.5, dark);
    canvas.drawCircle(Offset(size.width * 0.56, size.height * 0.28), 3.5, dark);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.32),
        width: 34,
        height: 22,
      ),
      0,
      math.pi,
      false,
      Paint()
        ..color = dark.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    final thumbPath =
        Path()
          ..moveTo(size.width * 0.29, size.height * 0.48)
          ..quadraticBezierTo(
            size.width * 0.19,
            size.height * 0.38,
            size.width * 0.2,
            size.height * 0.28,
          )
          ..quadraticBezierTo(
            size.width * 0.25,
            size.height * 0.25,
            size.width * 0.29,
            size.height * 0.32,
          )
          ..quadraticBezierTo(
            size.width * 0.26,
            size.height * 0.4,
            size.width * 0.35,
            size.height * 0.48,
          );
    canvas.drawPath(thumbPath, skin);
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.29), 10, skin);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.64, size.height * 0.59, 58, 44),
        const Radius.circular(10),
      ),
      tool,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.66, size.height * 0.55, 30, 14),
        const Radius.circular(8),
      ),
      Paint()..color = accent,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.68, size.height * 0.66, 20, 7),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.52),
    );
  }

  @override
  bool shouldRepaint(covariant _WorkerPainter oldDelegate) {
    return oldDelegate.accent != accent;
  }
}
