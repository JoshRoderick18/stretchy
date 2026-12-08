import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/session/application/session_controller.dart';
import 'package:stretchy/session/domain/segment.dart';
import 'package:stretchy/session/domain/session_engine.dart';
import 'package:stretchy/session/domain/session_event.dart';
import 'package:stretchy/session/domain/session_plan.dart';

import '../support/fixtures.dart';
import '../support/recording_cue_player.dart';

void main() {
  test('a huge time jump finishes exactly once and later input is ignored', () {
    final engine = SessionEngine(
      SessionPlan.fromRoutine(
        routineOf([
          stepOf(exerciseNamed('bridge'), 20),
          stepOf(exerciseNamed('knee', sided: true), 10),
        ]),
      ),
    )..start();

    final events = engine.advance(const Duration(hours: 5));

    expect(events.whereType<SessionFinished>(), hasLength(1));
    expect(events.last, isA<SessionFinished>());
    expect(engine.snapshot.isFinished, isTrue);
    expect(engine.advance(const Duration(seconds: 5)), isEmpty);
    expect(engine.skipToNextExercise(), isEmpty);
    expect(engine.restartOrPreviousExercise(), isEmpty);
  });

  test('a jump over a whole lead-in reports each second once and in order', () {
    final engine = SessionEngine(
      SessionPlan.fromRoutine(routineOf([stepOf(exerciseNamed('bridge'), 20)], prepareSeconds: 12)),
    )..start();

    final events = engine.advance(const Duration(seconds: 12));

    expect(
      [for (final event in events.whereType<SecondsLeft>()) event.seconds],
      [11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1],
    );
    expect(engine.snapshot.segment.kind, SegmentKind.work);
  });

  test('a pause in the last second holds the exercise until it resumes', () {
    final engine = SessionEngine(
      SessionPlan.fromRoutine(routineOf([stepOf(exerciseNamed('bridge'), 10)], prepareSeconds: 5)),
    )..start();
    engine.advance(const Duration(seconds: 14, milliseconds: 500));

    engine.pause();

    expect(engine.advance(const Duration(seconds: 10)), isEmpty);
    expect(engine.snapshot.segment.kind, SegmentKind.work);

    engine.resume();

    expect(engine.advance(const Duration(seconds: 1)).last, isA<SessionFinished>());
  });

  test('going back on the first exercise restarts its preparation', () {
    final engine = SessionEngine(
      SessionPlan.fromRoutine(
        routineOf([stepOf(exerciseNamed('bridge'), 10), stepOf(exerciseNamed('knee'), 10)]),
      ),
    )..start();
    engine.advance(const Duration(seconds: 15));

    final events = engine.restartOrPreviousExercise();

    expect(events.single, isA<SegmentStarted>());
    expect(engine.snapshot.segment.kind, SegmentKind.prepare);
    expect(engine.snapshot.segment.exerciseIndex, 0);
  });

  test('a sided exercise runs one side, the switch, the other side and then the rest', () {
    final engine = SessionEngine(
      SessionPlan.fromRoutine(
        routineOf([
          stepOf(exerciseNamed('knee', sided: true), 10),
          stepOf(exerciseNamed('bridge'), 10),
        ], prepareSeconds: 5),
      ),
    )..start();
    final kinds = <SegmentKind>[];

    for (var second = 0; second < 80; second++) {
      for (final event in engine.advance(const Duration(seconds: 1))) {
        if (event is SegmentStarted) {
          kinds.add(event.segment.kind);
        }
      }
    }

    expect(kinds, [
      SegmentKind.work,
      SegmentKind.switchSide,
      SegmentKind.work,
      SegmentKind.rest,
      SegmentKind.work,
    ]);
  });

  test('a routine with one exercise announces it, counts down and finishes', () async {
    final cuePlayer = RecordingCuePlayer();
    final controller = SessionController(
      plan: SessionPlan.fromRoutine(
        routineOf([stepOf(exerciseNamed('bridge'), 5)], prepareSeconds: 6),
      ),
      cuePlayer: cuePlayer,
    );
    addTearDown(controller.dispose);
    await controller.start();

    for (var second = 0; second < 40; second++) {
      controller.tick(const Duration(seconds: 1));
    }

    final spoken = [for (final clips in cuePlayer.played) clips.join('+')];
    expect(spoken.first, 'first_exercise+name_bridge+hint_bridge');
    expect(
      spoken,
      containsAllInOrder([
        'starting_in_three',
        'two',
        'one',
        'go',
        'tick',
        'tick',
        'tick',
        'finish+routine_complete',
      ]),
    );
    expect(controller.snapshot.isFinished, isTrue);
  });
}
