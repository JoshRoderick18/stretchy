import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/routines/domain/equipment.dart';
import 'package:stretchy/routines/domain/program.dart';
import 'package:stretchy/routines/domain/routine.dart';

import '../support/fixtures.dart';

void main() {
  final routine = routineOf([
    stepOf(exerciseNamed('stretch'), 30),
    stepOf(exerciseNamed('band_pull', equipment: Equipment.band), 40, restSeconds: 20),
    stepOf(exerciseNamed('balance', sided: true), 30),
  ]);

  test('without the equipment a routine drops the steps that need it and keeps the rest', () {
    final available = routine.availableWith(const {});

    expect(available.steps.map((step) => step.exercise.id), ['stretch', 'balance']);
    expect(available.id, routine.id);
    expect(available.name, routine.name);
    expect(available.cover.id, routine.cover.id);
    expect(available.rest, routine.rest);
  });

  test('with the equipment a routine keeps every step', () {
    final available = routine.availableWith(const {Equipment.band});

    expect(available.steps.map((step) => step.exercise.id), ['stretch', 'band_pull', 'balance']);
  });

  test('a routine names the equipment its steps need', () {
    expect(routine.equipment, {Equipment.band});
    expect(routine.availableWith(const {}).equipment, isEmpty);
  });

  test('a program names the equipment of its routines and narrows them to what is owned', () {
    final program = Program(
      id: 'feet',
      name: 'Feet',
      summary: '',
      tone: RoutineTone.leaf,
      careNote: '',
      cover: exerciseNamed('stretch'),
      routines: [routine],
    );

    expect(program.equipment, {Equipment.band});
    expect(program.availableWith(const {}).routines.single.steps.map((step) => step.exercise.id), [
      'stretch',
      'balance',
    ]);
    expect(program.availableWith(const {Equipment.band}).routines.single.steps, hasLength(3));
    expect(program.availableWith(const {}).name, 'Feet');
  });
}
