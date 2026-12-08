import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/session/application/session_controller.dart';
import 'package:stretchy/session/domain/segment.dart';
import 'package:stretchy/session/domain/session_plan.dart';

import '../support/fixtures.dart';
import '../support/recording_cue_player.dart';

const _oneSecond = Duration(seconds: 1);

void main() {
  late RecordingCuePlayer cuePlayer;
  late SessionController controller;

  setUp(() {
    cuePlayer = RecordingCuePlayer();
    controller = SessionController(
      plan: SessionPlan.fromRoutine(
        routineOf([
          stepOf(exerciseNamed('bridge'), 20),
          stepOf(exerciseNamed('knee', sided: true), 10),
        ]),
      ),
      cuePlayer: cuePlayer,
    );
  });

  tearDown(() => controller.dispose());

  test('starting preloads the clips and announces the first exercise', () async {
    await controller.start();

    expect(cuePlayer.preloaded, containsAll(['first_exercise', 'name_bridge', 'rest_15', 'tick']));
    expect(cuePlayer.played, [
      ['first_exercise', 'name_bridge', 'hint_bridge'],
    ]);
    expect(controller.snapshot.segment.kind, SegmentKind.prepare);
  });

  test('the lead-in says "empezamos en tres", then two, one and chimes', () async {
    await controller.start();
    cuePlayer.played.clear();

    for (var second = 0; second < 10; second++) {
      controller.tick(_oneSecond);
    }

    expect(cuePlayer.played, [
      ['starting_in_three'],
      ['two'],
      ['one'],
      ['go'],
    ]);
    expect(controller.snapshot.segment.kind, SegmentKind.work);
  });

  test('a rest announces its seconds and the next exercise', () async {
    await controller.start();
    controller.tick(const Duration(seconds: 10));
    cuePlayer.played.clear();

    controller.tick(const Duration(seconds: 20));

    expect(cuePlayer.played.last, ['rest_15', 'next_exercise', 'name_knee', 'hint_knee']);
  });

  test('pausing silences the voice and freezes the session', () async {
    await controller.start();
    controller.tick(const Duration(seconds: 2));

    controller.pause();
    controller.tick(const Duration(seconds: 5));

    expect(cuePlayer.stops, 1);
    expect(controller.snapshot.isPaused, isTrue);
    expect(controller.snapshot.secondsLeft, 8);

    controller.resume();
    controller.tick(_oneSecond);

    expect(controller.snapshot.isPaused, isFalse);
    expect(controller.snapshot.secondsLeft, 7);
  });

  test('listeners hear about a new second but not about every frame', () async {
    await controller.start();
    var notifications = 0;
    controller.addListener(() => notifications++);

    for (var frame = 0; frame < 5; frame++) {
      controller.tick(const Duration(milliseconds: 100));
    }
    expect(notifications, 0);

    controller.tick(const Duration(milliseconds: 600));
    expect(notifications, 1);
  });

  test('the progress values follow the clock on every frame', () async {
    await controller.start();

    controller.tick(const Duration(seconds: 5));

    expect(controller.segmentProgress.value, closeTo(0.5, 0.0001));
    expect(controller.exerciseProgress.value, closeTo(5 / 30, 0.0001));
  });

  test('skipping and going back announce the exercise they land on', () async {
    await controller.start();
    cuePlayer.played.clear();

    controller.skip();
    expect(cuePlayer.played.last, ['rest_15', 'next_exercise', 'name_knee', 'hint_knee']);
    expect(controller.snapshot.segment.exercise.id, 'knee');

    controller.back();
    expect(cuePlayer.played.last, ['first_exercise', 'name_bridge', 'hint_bridge']);
    expect(controller.snapshot.segment.exercise.id, 'bridge');
  });

  test('finishing celebrates and reports the session as finished', () async {
    await controller.start();
    controller.skip();

    controller.skip();

    expect(cuePlayer.played.last, ['finish', 'routine_complete']);
    expect(controller.snapshot.isFinished, isTrue);
  });
}
