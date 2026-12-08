import 'dart:ui';

import '../routines/domain/routine.dart';

abstract final class Palette {
  static const skyTop = Color(0xFFFBFEFF);
  static const skyBottom = Color(0xFFD7EDFA);
  static const ink = Color(0xFF1F3B57);
  static const inkSoft = Color(0xFF5F7F9B);
  static const surface = Color(0xFFFFFFFF);
  static const outline = Color(0xFFDDEBF4);
  static const focus = Color(0xFF29A9F0);
  static const focusDeep = Color(0xFF1687D0);
  static const go = Color(0xFF2FC08B);
  static const goDeep = Color(0xFF1C9E70);
  static const rest = Color(0xFFFFAE3D);
  static const restDeep = Color(0xFFE5811A);
  static const switchSide = Color(0xFF8B7BF2);
  static const switchSideDeep = Color(0xFF6A58DD);
  static const shadow = Color(0x334C8FB8);
}

class ToneColors {
  const ToneColors({required this.light, required this.strong, required this.deep});

  final Color light;
  final Color strong;
  final Color deep;
}

extension RoutineToneColors on RoutineTone {
  ToneColors get colors {
    return switch (this) {
      RoutineTone.sky => const ToneColors(
        light: Color(0xFFDDF1FF),
        strong: Color(0xFF35AEEF),
        deep: Color(0xFF1687D0),
      ),
      RoutineTone.leaf => const ToneColors(
        light: Color(0xFFDDF7EA),
        strong: Color(0xFF34C48E),
        deep: Color(0xFF1C9E70),
      ),
      RoutineTone.coral => const ToneColors(
        light: Color(0xFFFFE6DD),
        strong: Color(0xFFFF8A65),
        deep: Color(0xFFE2603A),
      ),
    };
  }
}
