import '../../routines/domain/routine.dart';
import 'segment.dart';

class SessionPlan {
  SessionPlan._(this.routine, this.segments);

  factory SessionPlan.fromRoutine(Routine routine) {
    final segments = <Segment>[];
    for (var index = 0; index < routine.steps.length; index++) {
      final step = routine.steps[index];
      segments.add(_leadInFor(routine, step, index));
      segments.addAll(_workFor(routine, step, index));
    }
    return SessionPlan._(routine, List.unmodifiable(segments));
  }

  final Routine routine;
  final List<Segment> segments;

  int get exerciseCount => routine.steps.length;

  Duration get totalDuration => durationFrom(0);

  int leadInIndexOf(int exerciseIndex) {
    return segments.indexWhere(
      (segment) => segment.exerciseIndex == exerciseIndex && segment.isLeadIn,
    );
  }

  Duration durationFrom(int segmentIndex) {
    var total = Duration.zero;
    for (var index = segmentIndex; index < segments.length; index++) {
      total += segments[index].duration;
    }
    return total;
  }

  static Segment _leadInFor(Routine routine, RoutineStep step, int index) {
    if (index == 0) {
      return Segment(
        kind: SegmentKind.prepare,
        exerciseIndex: index,
        exercise: step.exercise,
        duration: routine.prepare,
      );
    }
    return Segment(
      kind: SegmentKind.rest,
      exerciseIndex: index,
      exercise: step.exercise,
      duration: step.restBefore ?? routine.rest,
    );
  }

  static List<Segment> _workFor(Routine routine, RoutineStep step, int index) {
    Segment work(ExerciseSide side) {
      return Segment(
        kind: SegmentKind.work,
        exerciseIndex: index,
        exercise: step.exercise,
        duration: step.work,
        side: side,
      );
    }

    if (!step.exercise.sided) {
      return [work(ExerciseSide.both)];
    }
    return [
      work(ExerciseSide.first),
      Segment(
        kind: SegmentKind.switchSide,
        exerciseIndex: index,
        exercise: step.exercise,
        duration: routine.switchSide,
        side: ExerciseSide.second,
      ),
      work(ExerciseSide.second),
    ];
  }
}
