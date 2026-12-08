import 'package:flutter/material.dart';

import 'palette.dart';

typedef FocusAwareBuilder = Widget Function(BuildContext context, bool focused);

class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.autofocus = false,
    this.focusNode,
  });

  final VoidCallback onPressed;
  final FocusAwareBuilder builder;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: SystemMouseCursors.click,
      onFocusChange: (focused) => setState(() => _focused = focused),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (intent) {
            widget.onPressed();
            return null;
          },
        ),
      },
      child: GestureDetector(
        onTap: widget.onPressed,
        child: widget.builder(context, _focused),
      ),
    );
  }
}

class FocusHalo extends StatefulWidget {
  const FocusHalo({
    super.key,
    required this.focused,
    required this.radius,
    required this.child,
    this.ringColor = Palette.focus,
    this.glowColor = Palette.focus,
    this.scale = 1.05,
  });

  final bool focused;
  final double radius;
  final Widget child;
  final Color ringColor;
  final Color glowColor;
  final double scale;

  @override
  State<FocusHalo> createState() => _FocusHaloState();
}

class _FocusHaloState extends State<FocusHalo> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(FocusHalo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focused != widget.focused) {
      _syncPulse();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _syncPulse() {
    if (widget.focused) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(widget.radius);
    return AnimatedScale(
      scale: widget.focused ? widget.scale : 1,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          final glow = widget.focused ? 0.30 + 0.35 * _pulse.value : 0.0;
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: shape,
              boxShadow: [
                if (widget.focused)
                  BoxShadow(
                    color: widget.glowColor.withValues(alpha: glow),
                    blurRadius: 26,
                    spreadRadius: 3,
                  ),
              ],
            ),
            child: child,
          );
        },
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: shape,
            border: Border.all(
              color: widget.focused ? widget.ringColor : const Color(0x00000000),
              width: 4,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
