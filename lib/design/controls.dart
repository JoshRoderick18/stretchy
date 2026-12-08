import 'package:flutter/material.dart';

import 'app_text.dart';
import 'palette.dart';
import 'pressable.dart';

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = Palette.focus,
    this.deepColor = Palette.focusDeep,
    this.filled = true,
    this.autofocus = false,
    this.focusNode,
    this.width,
    this.height = 56,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color color;
  final Color deepColor;
  final bool filled;
  final bool autofocus;
  final FocusNode? focusNode;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? Palette.surface : Palette.ink;
    return Pressable(
      onPressed: onPressed,
      autofocus: autofocus,
      focusNode: focusNode,
      builder: (context, focused) {
        return FocusHalo(
          focused: focused,
          radius: height / 2,
          ringColor: filled ? Palette.surface : Palette.focus,
          glowColor: filled ? color : Palette.focus,
          child: Container(
            width: width,
            height: height,
            padding: EdgeInsets.symmetric(horizontal: width == null ? 26 : 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(height / 2),
              gradient: filled
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [color, deepColor],
                    )
                  : null,
              color: filled ? null : Palette.surface,
              border: filled ? null : Border.all(color: Palette.outline, width: 2),
              boxShadow: const [
                BoxShadow(color: Palette.shadow, blurRadius: 14, offset: Offset(0, 6)),
              ],
            ),
            child: Row(
              mainAxisSize: width == null ? MainAxisSize.min : MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: foreground, size: height * 0.46),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: AppText.style(height * 0.36, weight: 800, color: foreground),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class Tag extends StatelessWidget {
  const Tag({
    super.key,
    required this.label,
    this.icon,
    this.background = Palette.surface,
    this.foreground = Palette.ink,
    this.size = 13,
  });

  final String label;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: size * 0.85, vertical: size * 0.35),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 1.4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: foreground, size: size * 1.25),
            SizedBox(width: size * 0.35),
          ],
          Text(
            label,
            style: AppText.style(size, weight: 800, color: foreground),
          ),
        ],
      ),
    );
  }
}

class KeyHint {
  const KeyHint(this.keyLabel, this.action) : keyIcons = const [];

  const KeyHint.icons(this.keyIcons, this.action) : keyLabel = null;

  final String? keyLabel;
  final List<IconData> keyIcons;
  final String action;
}

class KeyHints extends StatelessWidget {
  const KeyHints({super.key, required this.hints});

  final List<KeyHint> hints;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, hint) in hints.indexed) ...[
          if (index > 0) const SizedBox(width: 16),
          Container(
            height: 22,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: hint.keyLabel == null ? 4 : 9),
            decoration: BoxDecoration(
              color: Palette.surface,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: Palette.outline, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hint.keyLabel case final label?)
                  Text(label, style: AppText.style(12, weight: 800, height: 1.1)),
                for (final icon in hint.keyIcons) Icon(icon, color: Palette.ink, size: 17),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            hint.action,
            style: AppText.style(13, weight: 700, color: Palette.inkSoft),
          ),
        ],
      ],
    );
  }
}

class BrandBar extends StatelessWidget {
  const BrandBar({super.key, required this.trailing});

  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const LogoMark(size: 40),
        const SizedBox(width: 12),
        Text('Stretchy', style: AppText.style(28, weight: 900)),
        const Spacer(),
        trailing,
      ],
    );
  }
}

class LogoMark extends StatelessWidget {
  const LogoMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: const _LogoPainter());
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final width = size.width;
    final height = size.height;
    canvas.drawOval(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Palette.focus, Palette.go],
        ).createShader(bounds),
    );
    final wave = Path()
      ..moveTo(width * 0.22, height * 0.64)
      ..cubicTo(width * 0.40, height * 0.30, width * 0.56, height * 0.86, width * 0.78, height * 0.48);
    canvas.drawPath(
      wave,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 0.12
        ..strokeCap = StrokeCap.round
        ..color = Palette.surface,
    );
    canvas.drawCircle(
      Offset(width * 0.68, height * 0.27),
      width * 0.075,
      Paint()..color = Palette.surface,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}

class SoftPageRoute<T> extends PageRouteBuilder<T> {
  SoftPageRoute({required WidgetBuilder builder})
    : super(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (context, animation, secondaryAnimation) => builder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final eased = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: eased,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1).animate(eased),
              child: child,
            ),
          );
        },
      );
}
