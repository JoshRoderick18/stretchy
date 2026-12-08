import 'package:flutter/painting.dart';

import 'palette.dart';

abstract final class AppText {
  static const family = 'Nunito';

  static TextStyle style(
    double size, {
    int weight = 700,
    Color color = Palette.ink,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      fontVariations: [FontVariation('wght', weight.toDouble())],
      decoration: TextDecoration.none,
    );
  }
}

String clockText(Duration duration) {
  final seconds = (duration.inMicroseconds / Duration.microsecondsPerSecond).ceil();
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

String minutesText(Duration duration) {
  return '${(duration.inSeconds / 60).round()} min';
}
