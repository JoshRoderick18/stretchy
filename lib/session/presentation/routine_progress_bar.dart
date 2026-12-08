import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../design/palette.dart';

class RoutineProgressBar extends StatelessWidget {
  const RoutineProgressBar({
    super.key,
    required this.exerciseCount,
    required this.currentIndex,
    required this.currentProgress,
    required this.color,
  });

  final int exerciseCount;
  final int currentIndex;
  final ValueListenable<double> currentProgress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: const Size(double.infinity, 10),
        painter: _ProgressPainter(
          exerciseCount: exerciseCount,
          currentIndex: currentIndex,
          currentProgress: currentProgress,
          color: color,
        ),
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter({
    required this.exerciseCount,
    required this.currentIndex,
    required this.currentProgress,
    required this.color,
  }) : super(repaint: currentProgress);

  final int exerciseCount;
  final int currentIndex;
  final ValueListenable<double> currentProgress;
  final Color color;

  static const _gap = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final width = (size.width - _gap * (exerciseCount - 1)) / exerciseCount;
    final radius = Radius.circular(size.height / 2);
    final track = Paint()..color = Palette.surface.withValues(alpha: 0.85);
    final fill = Paint()..color = color;
    for (var index = 0; index < exerciseCount; index++) {
      final left = index * (width + _gap);
      final slot = RRect.fromLTRBR(left, 0, left + width, size.height, radius);
      canvas.drawRRect(slot, track);
      final filled = _filledShareOf(index);
      if (filled <= 0) {
        continue;
      }
      canvas.save();
      canvas.clipRRect(slot);
      canvas.drawRect(Rect.fromLTWH(left, 0, width * filled, size.height), fill);
      canvas.restore();
    }
  }

  double _filledShareOf(int index) {
    if (index < currentIndex) {
      return 1;
    }
    return index == currentIndex ? currentProgress.value.clamp(0.0, 1.0) : 0;
  }

  @override
  bool shouldRepaint(_ProgressPainter oldDelegate) {
    return oldDelegate.exerciseCount != exerciseCount ||
        oldDelegate.currentIndex != currentIndex ||
        oldDelegate.color != color;
  }
}
