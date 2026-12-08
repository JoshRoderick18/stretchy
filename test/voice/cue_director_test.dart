import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/session/domain/segment.dart';
import 'package:stretchy/session/domain/session_event.dart';
import 'package:stretchy/session/domain/session_plan.dart';
import 'package:stretchy/voice/cue_director.dart';

import '../support/fixtures.dart';

void main() {
  const director = CueDirector();
  final plan = SessionPlan.fromRoutine(
    routineOf([
      stepOf(exerciseNamed('bridge'), 60),
      stepOf(exerciseNamed('knee', sided: true), 30, restSeconds: 20),
    ]),
  );
  final prepare = plan.segments[0];
  final work = plan.segments[1];
  final rest = plan.segments[2];
  final switchSide = plan.segments.firstWhere((segment) => segment.kind == SegmentKind.switchSide);

  test('the first lead-in names the first exercise and how to get in position', () {
    expect(director.clipsFor(SegmentStarted(prepare)), [
      'first_exercise',
      'name_bridge',
      'hint_bridge',
    ]);
  });

  test('a rest says its seconds and then announces the next exercise', () {
    expect(director.clipsFor(SegmentStarted(rest)), [
      'rest_20',
      'next_exercise',
      'name_knee',
      'hint_knee',
    ]);
  });

  test('a lead-in ends with "empezamos en tres" as one clip, then two and one', () {
    expect(director.clipsFor(SecondsLeft(rest, 4)), ['starting_in_three']);
    expect(director.clipsFor(SecondsLeft(rest, 3)), isEmpty);
    expect(director.clipsFor(SecondsLeft(rest, 2)), ['two']);
    expect(director.clipsFor(SecondsLeft(rest, 1)), ['one']);
    expect(director.clipsFor(SecondsLeft(prepare, 4)), ['starting_in_three']);
  });

  test('a lead-in stays quiet before its last four seconds', () {
    expect(director.clipsFor(SecondsLeft(rest, 5)), isEmpty);
    expect(director.clipsFor(SecondsLeft(rest, 12)), isEmpty);
  });

  test('an exercise starts with a chime and ends with three ticks', () {
    expect(director.clipsFor(SegmentStarted(work)), ['go']);
    expect(director.clipsFor(SecondsLeft(work, 3)), ['tick']);
    expect(director.clipsFor(SecondsLeft(work, 2)), ['tick']);
    expect(director.clipsFor(SecondsLeft(work, 1)), ['tick']);
    expect(director.clipsFor(SecondsLeft(work, 4)), isEmpty);
  });

  test('a side switch is announced and ticks down', () {
    expect(director.clipsFor(SegmentStarted(switchSide)), ['switch_side']);
    expect(director.clipsFor(SecondsLeft(switchSide, 2)), ['tick']);
  });

  test('the end of the routine is celebrated', () {
    expect(director.clipsFor(const SessionFinished()), ['finish', 'routine_complete']);
  });

  test('lists every clip a plan can need', () {
    expect(
      director.clipsNeededBy(plan),
      containsAll([
        'first_exercise',
        'next_exercise',
        'starting_in_three',
        'two',
        'one',
        'switch_side',
        'routine_complete',
        'go',
        'tick',
        'finish',
        'rest_20',
        'name_bridge',
        'hint_bridge',
        'name_knee',
        'hint_knee',
      ]),
    );
  });
}
