import 'package:flutter/material.dart';

import '../../design/palette.dart';
import '../domain/segment.dart';
import '../domain/session_snapshot.dart';

class SegmentLook {
  const SegmentLook({
    required this.status,
    required this.caption,
    required this.icon,
    required this.color,
    required this.deepColor,
  });

  final String status;
  final String caption;
  final IconData icon;
  final Color color;
  final Color deepColor;

  static SegmentLook of(SegmentKind kind) {
    return switch (kind) {
      SegmentKind.prepare => const SegmentLook(
        status: 'Prepárate',
        caption: 'para empezar',
        icon: Icons.accessibility_new_rounded,
        color: Palette.rest,
        deepColor: Palette.restDeep,
      ),
      SegmentKind.rest => const SegmentLook(
        status: 'Descanso',
        caption: 'para empezar',
        icon: Icons.spa_rounded,
        color: Palette.rest,
        deepColor: Palette.restDeep,
      ),
      SegmentKind.work => const SegmentLook(
        status: 'En marcha',
        caption: 'segundos',
        icon: Icons.play_arrow_rounded,
        color: Palette.go,
        deepColor: Palette.goDeep,
      ),
      SegmentKind.switchSide => const SegmentLook(
        status: 'Cambio de lado',
        caption: 'para seguir',
        icon: Icons.swap_horiz_rounded,
        color: Palette.switchSide,
        deepColor: Palette.switchSideDeep,
      ),
    };
  }
}

String headingOf(SessionSnapshot snapshot) {
  return switch (snapshot.segment.kind) {
    SegmentKind.prepare => 'PRIMER EJERCICIO',
    SegmentKind.rest => 'SIGUIENTE EJERCICIO',
    SegmentKind.work ||
    SegmentKind.switchSide => 'EJERCICIO ${snapshot.exerciseNumber} DE ${snapshot.exerciseCount}',
  };
}

String? sideLabelOf(Segment segment) {
  return switch (segment.side) {
    ExerciseSide.first => 'Lado 1 de 2',
    ExerciseSide.second => 'Lado 2 de 2',
    ExerciseSide.both => segment.exercise.sided ? 'Dos lados' : null,
  };
}
