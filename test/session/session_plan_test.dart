import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/session/domain/segment.dart';
import 'package:stretchy/session/domain/session_plan.dart';

import '../support/fixtures.dart';

void main() {
  test('the first exercise opens with a prepare lead-in and the rest with a rest', () {
    final plan = SessionPlan.fromRoutine(
      routineOf([
        stepOf(exerciseNamed('a'), 60),
        stepOf(exerciseNamed('b'), 45),
      ]),
    );

    expect(plan.segments.map((segment) => segment.kind), [
      SegmentKind.prepare,
      SegmentKind.work,
      SegmentKind.rest,
      SegmentKind.work,
    ]);
    expect(plan.segments[0].duration, const Duration(seconds: 10));
    expect(plan.segments[1].duration, const Duration(seconds: 60));
    expect(plan.segments[2].duration, const Duration(seconds: 15));
    expect(plan.segments[2].exerciseIndex, 1);
    expect(plan.segments[3].duration, const Duration(seconds: 45));
  });

  test('a step can override the rest before it', () {
    final plan = SessionPlan.fromRoutine(
      routineOf([
        stepOf(exerciseNamed('a'), 60),
        stepOf(exerciseNamed('b'), 45, restSeconds: 20),
      ]),
    );

    expect(plan.segments[2].kind, SegmentKind.rest);
    expect(plan.segments[2].duration, const Duration(seconds: 20));
  });

  test('a sided exercise runs one side, a switch, and the other side', () {
    final plan = SessionPlan.fromRoutine(
      routineOf([stepOf(exerciseNamed('knee', sided: true), 30)]),
    );

    expect(plan.segments.map((segment) => segment.kind), [
      SegmentKind.prepare,
      SegmentKind.work,
      SegmentKind.switchSide,
      SegmentKind.work,
    ]);
    expect(plan.segments[1].side, ExerciseSide.first);
    expect(plan.segments[2].side, ExerciseSide.second);
    expect(plan.segments[2].duration, const Duration(seconds: 5));
    expect(plan.segments[3].side, ExerciseSide.second);
    expect(plan.segments[3].duration, const Duration(seconds: 30));
  });

  test('reports the total duration and where each exercise begins', () {
    final plan = SessionPlan.fromRoutine(
      routineOf([
        stepOf(exerciseNamed('a'), 60),
        stepOf(exerciseNamed('knee', sided: true), 30),
      ]),
    );

    expect(plan.exerciseCount, 2);
    expect(plan.totalDuration, const Duration(seconds: 10 + 60 + 15 + 30 + 5 + 30));
    expect(plan.leadInIndexOf(0), 0);
    expect(plan.leadInIndexOf(1), 2);
    expect(plan.durationFrom(2), const Duration(seconds: 15 + 30 + 5 + 30));
  });
}
