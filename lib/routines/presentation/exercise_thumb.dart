import 'package:flutter/material.dart';

import '../../design/palette.dart';
import '../domain/exercise.dart';

abstract final class ExerciseMedia {
  static String videoOf(Exercise exercise) => 'assets/videos/${exercise.id}.mp4';

  static String thumbOf(Exercise exercise) => 'assets/thumbs/${exercise.id}.jpg';
}

class ExerciseThumb extends StatelessWidget {
  const ExerciseThumb({super.key, required this.exercise, this.mirrored = false});

  final Exercise exercise;
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    return Transform.flip(
      flipX: mirrored,
      child: Image.asset(
        ExerciseMedia.thumbOf(exercise),
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) {
          return const ColoredBox(
            color: Palette.outline,
            child: Center(
              child: Icon(Icons.self_improvement_rounded, color: Palette.inkSoft, size: 40),
            ),
          );
        },
      ),
    );
  }
}
