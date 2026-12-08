import 'equipment.dart';
import 'exercise.dart';

enum RoutineTone { sky, leaf, coral }

class RoutineStep {
  const RoutineStep({required this.exercise, required this.work, this.restBefore});

  final Exercise exercise;
  final Duration work;
  final Duration? restBefore;
}

class Routine {
  const Routine({
    required this.id,
    required this.name,
    required this.summary,
    required this.tone,
    required this.prepare,
    required this.rest,
    required this.switchSide,
    required this.steps,
    required this.cover,
  });

  final String id;
  final String name;
  final String summary;
  final RoutineTone tone;
  final Duration prepare;
  final Duration rest;
  final Duration switchSide;
  final List<RoutineStep> steps;
  final Exercise cover;

  Set<Equipment> get equipment => {
    for (final step in steps) ?step.exercise.equipment,
  };

  Routine availableWith(Set<Equipment> owned) {
    final available = [
      for (final step in steps)
        if (step.exercise.equipment == null || owned.contains(step.exercise.equipment)) step,
    ];
    if (available.length == steps.length) {
      return this;
    }
    return Routine(
      id: id,
      name: name,
      summary: summary,
      tone: tone,
      prepare: prepare,
      rest: rest,
      switchSide: switchSide,
      steps: List.unmodifiable(available),
      cover: cover,
    );
  }
}
