import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'palette.dart';

class SoftBackground extends StatefulWidget {
  const SoftBackground({super.key, this.animated = true});

  final bool animated;

  @override
  State<SoftBackground> createState() => _SoftBackgroundState();
}

class _SoftBackgroundState extends State<SoftBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    _syncMotion();
  }

  @override
  void didUpdateWidget(SoftBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animated != widget.animated) {
      _syncMotion();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  void _syncMotion() {
    if (widget.animated) {
      _drift.repeat();
    } else {
      _drift.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(painter: _BubblesPainter(_drift), size: Size.infinite),
    );
  }
}

class _Bubble {
  const _Bubble(this.center, this.radius, this.color, this.phase);

  final Offset center;
  final double radius;
  final Color color;
  final double phase;
}

class _BubblesPainter extends CustomPainter {
  _BubblesPainter(this.drift) : super(repaint: drift);

  final Animation<double> drift;

  static const _bubbles = [
    _Bubble(Offset(0.10, 0.16), 0.46, Color(0x66BFE6FF), 0.00),
    _Bubble(Offset(0.88, 0.10), 0.34, Color(0x59C6F4E2), 0.30),
    _Bubble(Offset(0.74, 0.90), 0.52, Color(0x52B5DBFA), 0.55),
    _Bubble(Offset(0.18, 0.98), 0.36, Color(0x47FFE2CC), 0.80),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Palette.skyTop, Palette.skyBottom],
        ).createShader(bounds),
    );
    for (final bubble in _bubbles) {
      final angle = 2 * math.pi * (drift.value + bubble.phase);
      final center = Offset(
        (bubble.center.dx + 0.030 * math.cos(angle)) * size.width,
        (bubble.center.dy + 0.045 * math.sin(angle)) * size.height,
      );
      final radius = bubble.radius * size.height;
      final area = Rect.fromCircle(center: center, radius: radius);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [bubble.color, bubble.color.withValues(alpha: 0)],
          ).createShader(area),
      );
    }
  }

  @override
  bool shouldRepaint(_BubblesPainter oldDelegate) => false;
}
