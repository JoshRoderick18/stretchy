import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../design/app_text.dart';
import '../../design/palette.dart';

class TimerRing extends StatelessWidget {
  const TimerRing({
    super.key,
    required this.progress,
    required this.secondsLeft,
    required this.caption,
    required this.color,
    required this.deepColor,
    this.size = 186,
  });

  final ValueListenable<double> progress;
  final int secondsLeft;
  final String caption;
  final Color color;
  final Color deepColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Palette.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Palette.shadow, blurRadius: 20, offset: Offset(0, 8)),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _RingPainter(progress: progress, color: color, deepColor: deepColor),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$secondsLeft',
                style: AppText.style(size * 0.38, weight: 900, height: 1),
              ),
              Text(
                caption,
                style: AppText.style(size * 0.075, weight: 700, color: Palette.inkSoft),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color, required this.deepColor})
    : super(repaint: progress);

  final ValueListenable<double> progress;
  final Color color;
  final Color deepColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.085;
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - stroke * 1.05;
    final area = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = Palette.outline,
    );
    final remaining = (1 - progress.value).clamp(0.0, 1.0);
    if (remaining <= 0) {
      return;
    }
    canvas.drawArc(
      area,
      -math.pi / 2,
      2 * math.pi * remaining,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, deepColor],
        ).createShader(area),
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.deepColor != deepColor;
  }
}
