import '../routines/domain/exercise.dart';
import '../session/domain/segment.dart';
import '../session/domain/session_event.dart';
import '../session/domain/session_plan.dart';

abstract final class CueIds {
  static const firstExercise = 'first_exercise';
  static const nextExercise = 'next_exercise';
  static const startingInThree = 'starting_in_three';
  static const two = 'two';
  static const one = 'one';
  static const switchSide = 'switch_side';
  static const routineComplete = 'routine_complete';
  static const go = 'go';
  static const tick = 'tick';
  static const finish = 'finish';

  static const soundEffects = {go, tick, finish};

  static String nameOf(Exercise exercise) => 'name_${exercise.id}';

  static String hintOf(Exercise exercise) => 'hint_${exercise.id}';

  static String restOf(Duration rest) => 'rest_${rest.inSeconds}';
}

class CueDirector {
  const CueDirector();

  static const _countdown = {
    4: CueIds.startingInThree,
    2: CueIds.two,
    1: CueIds.one,
  };

  List<String> clipsFor(SessionEvent event) {
    return switch (event) {
      SegmentStarted(:final segment) => _clipsForStartOf(segment),
      SecondsLeft(:final segment, :final seconds) => _clipsForSecondsLeft(segment, seconds),
      SessionFinished() => const [CueIds.finish, CueIds.routineComplete],
    };
  }

  Set<String> clipsNeededBy(SessionPlan plan) {
    return {
      ..._countdown.values,
      CueIds.switchSide,
      CueIds.routineComplete,
      ...CueIds.soundEffects,
      for (final segment in plan.segments) ..._clipsForStartOf(segment),
    };
  }

  List<String> _clipsForStartOf(Segment segment) {
    final announcement = [CueIds.nameOf(segment.exercise), CueIds.hintOf(segment.exercise)];
    return switch (segment.kind) {
      SegmentKind.prepare => [CueIds.firstExercise, ...announcement],
      SegmentKind.rest => [CueIds.restOf(segment.duration), CueIds.nextExercise, ...announcement],
      SegmentKind.work => const [CueIds.go],
      SegmentKind.switchSide => const [CueIds.switchSide],
    };
  }

  List<String> _clipsForSecondsLeft(Segment segment, int seconds) {
    if (segment.isLeadIn) {
      final clip = _countdown[seconds];
      return clip == null ? const [] : [clip];
    }
    return seconds <= 3 ? const [CueIds.tick] : const [];
  }
}
