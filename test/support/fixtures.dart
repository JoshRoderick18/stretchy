import 'package:stretchy/routines/domain/equipment.dart';
import 'package:stretchy/routines/domain/exercise.dart';
import 'package:stretchy/routines/domain/routine.dart';
import 'package:stretchy/session/domain/session_event.dart';

Exercise exerciseNamed(String id, {bool sided = false, Equipment? equipment}) {
  return Exercise(
    id: id,
    name: 'Name of $id',
    sided: sided,
    cues: const ['First cue', 'Second cue'],
    voiceHint: 'Hint for $id',
    equipment: equipment,
  );
}

Routine routineOf(
  List<RoutineStep> steps, {
  int prepareSeconds = 10,
  int restSeconds = 15,
  int switchSeconds = 5,
}) {
  return Routine(
    id: 'routine',
    name: 'Routine',
    summary: 'Summary',
    tone: RoutineTone.sky,
    prepare: Duration(seconds: prepareSeconds),
    rest: Duration(seconds: restSeconds),
    switchSide: Duration(seconds: switchSeconds),
    steps: steps,
    cover: steps.first.exercise,
  );
}

RoutineStep stepOf(Exercise exercise, int seconds, {int? restSeconds}) {
  return RoutineStep(
    exercise: exercise,
    work: Duration(seconds: seconds),
    restBefore: restSeconds == null ? null : Duration(seconds: restSeconds),
  );
}

String labelOf(SessionEvent event) {
  return switch (event) {
    SegmentStarted(:final segment) =>
      'start:${segment.kind.name}:${segment.exerciseIndex}',
    SecondsLeft(:final seconds) => 'left:$seconds',
    SessionFinished() => 'finished',
  };
}

List<String> labelsOf(Iterable<SessionEvent> events) {
  return events.map(labelOf).toList();
}
