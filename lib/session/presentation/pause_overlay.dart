import 'package:flutter/material.dart';

import '../../design/app_text.dart';
import '../../design/controls.dart';
import '../../design/palette.dart';

class PauseOverlay extends StatefulWidget {
  const PauseOverlay({super.key, required this.onResume, required this.onExit});

  final VoidCallback onResume;
  final VoidCallback onExit;

  @override
  State<PauseOverlay> createState() => _PauseOverlayState();
}

class _PauseOverlayState extends State<PauseOverlay> {
  final FocusNode _resumeFocus = FocusNode(debugLabel: 'resume');

  @override
  void initState() {
    super.initState();
    _resumeFocus.requestFocus();
  }

  @override
  void dispose() {
    _resumeFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Palette.ink.withValues(alpha: 0.6),
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.9, end: 1),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
          child: Container(
            width: 452,
            padding: const EdgeInsets.fromLTRB(32, 28, 32, 30),
            decoration: BoxDecoration(
              color: Palette.surface,
              borderRadius: BorderRadius.circular(36),
              boxShadow: const [
                BoxShadow(color: Color(0x55102A40), blurRadius: 40, offset: Offset(0, 16)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF1DC),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.pause_rounded, color: Palette.restDeep, size: 42),
                ),
                const SizedBox(height: 12),
                Text('En pausa', style: AppText.style(38, weight: 900)),
                const SizedBox(height: 4),
                Text(
                  'Tómate el tiempo que necesites.',
                  style: AppText.style(16.5, weight: 600, color: Palette.inkSoft),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PillButton(
                      label: 'Continuar',
                      icon: Icons.play_arrow_rounded,
                      color: Palette.go,
                      deepColor: Palette.goDeep,
                      focusNode: _resumeFocus,
                      width: 208,
                      height: 60,
                      onPressed: widget.onResume,
                    ),
                    const SizedBox(width: 16),
                    PillButton(
                      label: 'Salir',
                      filled: false,
                      width: 132,
                      height: 60,
                      onPressed: widget.onExit,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
