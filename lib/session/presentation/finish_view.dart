import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design/app_text.dart';
import '../../design/controls.dart';
import '../../design/palette.dart';
import '../../design/soft_background.dart';
import '../../routines/domain/routine.dart';
import '../../routines/presentation/routine_facts.dart';

class FinishView extends StatefulWidget {
  const FinishView({
    super.key,
    required this.routine,
    required this.onHome,
    required this.onRepeat,
  });

  final Routine routine;
  final VoidCallback onHome;
  final VoidCallback onRepeat;

  @override
  State<FinishView> createState() => _FinishViewState();
}

class _FinishViewState extends State<FinishView> with SingleTickerProviderStateMixin {
  final FocusNode _homeFocus = FocusNode(debugLabel: 'home');
  late final AnimationController _celebration;

  @override
  void initState() {
    super.initState();
    _celebration = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
      animationBehavior: AnimationBehavior.preserve,
    )..forward();
    _homeFocus.requestFocus();
  }

  @override
  void dispose() {
    _celebration.dispose();
    _homeFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routine = widget.routine;
    final tone = routine.tone.colors;
    return Stack(
      fit: StackFit.expand,
      children: [
        const SoftBackground(),
        RepaintBoundary(
          child: CustomPaint(painter: _ConfettiPainter(_celebration)),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: CurvedAnimation(
                  parent: _celebration,
                  curve: const Interval(0, 0.28, curve: Curves.easeOutBack),
                ),
                child: const _DoneBadge(),
              ),
              const SizedBox(height: 22),
              Text('¡Rutina completa!', style: AppText.style(48, weight: 900)),
              const SizedBox(height: 6),
              Text(
                'Buen trabajo. Tu cuerpo lo agradece.',
                style: AppText.style(19, weight: 600, color: Palette.inkSoft),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Tag(
                    label: routine.name,
                    background: tone.light,
                    foreground: tone.deep,
                    size: 15,
                  ),
                  const SizedBox(width: 10),
                  Tag(
                    label: routine.durationLabel,
                    icon: Icons.schedule_rounded,
                    background: Palette.surface,
                    foreground: tone.deep,
                    size: 15,
                  ),
                  const SizedBox(width: 10),
                  Tag(
                    label: routine.exerciseCountLabel,
                    icon: Icons.check_rounded,
                    background: Palette.surface,
                    foreground: tone.deep,
                    size: 15,
                  ),
                ],
              ),
              const SizedBox(height: 34),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PillButton(
                    label: 'Volver al inicio',
                    icon: Icons.home_rounded,
                    focusNode: _homeFocus,
                    width: 252,
                    height: 62,
                    onPressed: widget.onHome,
                  ),
                  const SizedBox(width: 16),
                  PillButton(
                    label: 'Repetir',
                    icon: Icons.replay_rounded,
                    filled: false,
                    width: 176,
                    height: 62,
                    onPressed: widget.onRepeat,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DoneBadge extends StatelessWidget {
  const _DoneBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 118,
      height: 118,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Palette.go, Palette.goDeep],
        ),
        border: Border.all(color: Palette.surface, width: 7),
        boxShadow: const [
          BoxShadow(color: Color(0x5535C28A), blurRadius: 30, offset: Offset(0, 12)),
        ],
      ),
      child: const Icon(Icons.check_rounded, color: Palette.surface, size: 76),
    );
  }
}

class _Piece {
  const _Piece(this.angle, this.reach, this.size, this.spin, this.color, this.round);

  final double angle;
  final double reach;
  final double size;
  final double spin;
  final Color color;
  final bool round;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.celebration) : super(repaint: celebration);

  final Animation<double> celebration;

  static const _colors = [
    Palette.focus,
    Palette.go,
    Palette.rest,
    Palette.switchSide,
    Color(0xFFFF8A65),
  ];

  static final List<_Piece> _pieces = _scatter();

  static List<_Piece> _scatter() {
    final random = math.Random(11);
    return [
      for (var index = 0; index < 54; index++)
        _Piece(
          -math.pi * (0.08 + 0.84 * random.nextDouble()),
          150 + 260 * random.nextDouble(),
          7 + 7 * random.nextDouble(),
          (random.nextDouble() - 0.5) * 14,
          _colors[index % _colors.length],
          index.isEven,
        ),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final time = celebration.value;
    if (time <= 0 || time >= 1) {
      return;
    }
    final origin = Offset(size.width / 2, size.height * 0.36);
    final burst = Curves.easeOutCubic.transform(time);
    final fade = (1 - ((time - 0.55) / 0.45).clamp(0.0, 1.0)).toDouble();
    for (final piece in _pieces) {
      final offset = Offset(
        math.cos(piece.angle) * piece.reach * burst,
        math.sin(piece.angle) * piece.reach * burst + 260 * time * time,
      );
      final paint = Paint()..color = piece.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(origin.dx + offset.dx, origin.dy + offset.dy);
      canvas.rotate(piece.spin * time);
      if (piece.round) {
        canvas.drawCircle(Offset.zero, piece.size / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: piece.size * 1.5, height: piece.size * 0.7),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => false;
}
