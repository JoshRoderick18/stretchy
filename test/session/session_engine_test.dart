import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/session/domain/segment.dart';
import 'package:stretchy/session/domain/session_engine.dart';
import 'package:stretchy/session/domain/session_event.dart';
import 'package:stretchy/session/domain/session_plan.dart';

import '../support/fixtures.dart';

const _oneSecond = Duration(seconds: 1);

SessionEngine _engineOf(List<({String id, int seconds, bool sided})> steps) {
  final routine = routineOf([
    for (final step in steps) stepOf(exerciseNamed(step.id, sided: step.sided), step.seconds),
  ]);
  return SessionEngine(SessionPlan.fromRoutine(routine));
}

SessionEngine _twoExercises() {
  return _engineOf([
    (id: 'a', seconds: 20, sided: false),
    (id: 'b', seconds: 20, sided: false),
  ]);
}

List<SessionEvent> _advanceBySeconds(SessionEngine engine, int seconds) {
  return [
    for (var second = 0; second < seconds; second++) ...engine.advance(_oneSecond),
  ];
}

void main() {
  test('starting announces the prepare lead-in of the first exercise', () {
    final engine = _twoExercises();

    expect(labelsOf(engine.start()), ['start:prepare:0']);
    expect(engine.snapshot.segment.kind, SegmentKind.prepare);
    expect(engine.snapshot.secondsLeft, 10);
  });

  test('time does not move before the session starts', () {
    final engine = _twoExercises();

    expect(engine.advance(const Duration(seconds: 3)), isEmpty);
    expect(engine.snapshot.elapsed, Duration.zero);
  });

  test('a lead-in counts every remaining second down and then starts the exercise', () {
    final engine = _twoExercises()..start();

    final events = _advanceBySeconds(engine, 10);

    expect(labelsOf(events), [
      'left:9',
      'left:8',
      'left:7',
      'left:6',
      'left:5',
      'left:4',
      'left:3',
      'left:2',
      'left:1',
      'start:work:0',
    ]);
    expect(engine.snapshot.segment.kind, SegmentKind.work);
    expect(engine.snapshot.elapsed, Duration.zero);
  });

  test('small frame steps emit each remaining second exactly once', () {
    final engine = _twoExercises()..start();

    final events = <SessionEvent>[];
    for (var frame = 0; frame < 625; frame++) {
      events.addAll(engine.advance(const Duration(milliseconds: 16)));
    }

    expect(labelsOf(events), [
      'left:9',
      'left:8',
      'left:7',
      'left:6',
      'left:5',
      'left:4',
      'left:3',
      'left:2',
      'left:1',
      'start:work:0',
    ]);
  });

  test('a long step carries the leftover time into the next segment', () {
    final engine = _twoExercises()..start();

    final events = engine.advance(const Duration(seconds: 12));

    expect(labelsOf(events).last, 'left:18');
    expect(labelsOf(events), contains('start:work:0'));
    expect(engine.snapshot.segment.kind, SegmentKind.work);
    expect(engine.snapshot.elapsed, const Duration(seconds: 2));
  });

  test('work is followed by the rest that leads into the next exercise', () {
    final engine = _twoExercises()..start();
    engine.advance(const Duration(seconds: 10));

    final events = _advanceBySeconds(engine, 20);

    expect(labelsOf(events).last, 'start:rest:1');
    expect(engine.snapshot.segment.exercise.id, 'b');
    expect(engine.snapshot.secondsLeft, 15);
  });

  test('pausing freezes the clock and resuming continues it', () {
    final engine = _twoExercises()..start();
    engine.advance(const Duration(seconds: 3));

    engine.pause();
    final whilePaused = engine.advance(const Duration(seconds: 5));

    expect(whilePaused, isEmpty);
    expect(engine.snapshot.isPaused, isTrue);
    expect(engine.snapshot.elapsed, const Duration(seconds: 3));

    engine.resume();
    engine.advance(_oneSecond);

    expect(engine.snapshot.isPaused, isFalse);
    expect(engine.snapshot.elapsed, const Duration(seconds: 4));
  });

  test('skipping jumps to the lead-in of the next exercise', () {
    final engine = _twoExercises()..start();
    engine.advance(const Duration(seconds: 14));

    final events = engine.skipToNextExercise();

    expect(labelsOf(events), ['start:rest:1']);
    expect(engine.snapshot.segment.exerciseIndex, 1);
    expect(engine.snapshot.elapsed, Duration.zero);
  });

  test('skipping from the last exercise finishes the session', () {
    final engine = _twoExercises()..start();
    engine.skipToNextExercise();

    final events = engine.skipToNextExercise();

    expect(labelsOf(events), ['finished']);
    expect(engine.snapshot.isFinished, isTrue);
  });

  test('going back during an exercise restarts that exercise', () {
    final engine = _twoExercises()..start();
    engine.skipToNextExercise();
    engine.advance(const Duration(seconds: 20));

    final events = engine.restartOrPreviousExercise();

    expect(labelsOf(events), ['start:rest:1']);
    expect(engine.snapshot.elapsed, Duration.zero);
  });

  test('going back during a lead-in returns to the previous exercise', () {
    final engine = _twoExercises()..start();
    engine.skipToNextExercise();

    final events = engine.restartOrPreviousExercise();

    expect(labelsOf(events), ['start:prepare:0']);
  });

  test('going back at the very beginning restarts the first lead-in', () {
    final engine = _twoExercises()..start();
    engine.advance(const Duration(seconds: 4));

    final events = engine.restartOrPreviousExercise();

    expect(labelsOf(events), ['start:prepare:0']);
    expect(engine.snapshot.elapsed, Duration.zero);
  });

  test('the session finishes after the last exercise and then stays still', () {
    final engine = _engineOf([(id: 'a', seconds: 5, sided: false)])..start();

    final events = engine.advance(const Duration(seconds: 15));

    expect(labelsOf(events).last, 'finished');
    expect(engine.snapshot.isFinished, isTrue);
    expect(engine.snapshot.remainingTotal, Duration.zero);
    expect(engine.advance(_oneSecond), isEmpty);
    expect(engine.skipToNextExercise(), isEmpty);
  });

  test('a sided exercise switches sides in the middle', () {
    final engine = _engineOf([(id: 'knee', seconds: 8, sided: true)])..start();

    final events = engine.advance(const Duration(seconds: 10 + 8 + 5 + 8));
    final starts = labelsOf(events).where((label) => label.startsWith('start')).toList();

    expect(starts, ['start:work:0', 'start:switchSide:0', 'start:work:0']);
    expect(labelsOf(events).last, 'finished');
  });

  test('the snapshot describes progress through the routine', () {
    final engine = _twoExercises()..start();
    engine.advance(const Duration(seconds: 15));

    final snapshot = engine.snapshot;

    expect(snapshot.exerciseNumber, 1);
    expect(snapshot.exerciseCount, 2);
    expect(snapshot.progress, closeTo(0.25, 0.0001));
    expect(snapshot.exerciseProgress, closeTo(0.5, 0.0001));
    expect(snapshot.secondsLeft, 15);
    expect(snapshot.nextExercise?.id, 'b');
    expect(snapshot.remainingTotal, const Duration(seconds: 15 + 15 + 20));
  });

  test('seconds left rounds a partial second up', () {
    final engine = _twoExercises()..start();
    engine.advance(const Duration(milliseconds: 2500));

    expect(engine.snapshot.secondsLeft, 8);
  });
}
