import '../../routines/domain/exercise.dart';

enum SegmentKind { prepare, rest, work, switchSide }

enum ExerciseSide { both, first, second }

class Segment {
  const Segment({
    required this.kind,
    required this.exerciseIndex,
    required this.exercise,
    required this.duration,
    this.side = ExerciseSide.both,
  });

  final SegmentKind kind;
  final int exerciseIndex;
  final Exercise exercise;
  final Duration duration;
  final ExerciseSide side;

  bool get isLeadIn => kind == SegmentKind.prepare || kind == SegmentKind.rest;
}
