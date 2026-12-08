import 'dart:convert';

import '../domain/equipment.dart';
import '../domain/exercise.dart';
import '../domain/program.dart';
import '../domain/routine.dart';

class RoutineCatalog {
  const RoutineCatalog(this.programs);

  factory RoutineCatalog.fromJson(String source) {
    final root = jsonDecode(source) as Map<String, dynamic>;
    final exercises = {
      for (final entry in root['exercises'] as List<dynamic>)
        (entry as Map<String, dynamic>)['id'] as String: _exerciseFrom(entry),
    };
    final routines = {
      for (final entry in root['routines'] as List<dynamic>)
        (entry as Map<String, dynamic>)['id'] as String: _routineFrom(entry, exercises),
    };
    final programs = [
      for (final entry in root['programs'] as List<dynamic>)
        _programFrom(entry as Map<String, dynamic>, routines, exercises),
    ];
    final catalog = RoutineCatalog(List.unmodifiable(programs));
    final listed = {for (final routine in catalog.routines) routine.id};
    for (final id in routines.keys) {
      if (!listed.contains(id)) {
        throw FormatException('Routine "$id" is not listed by any program');
      }
    }
    return catalog;
  }

  final List<Program> programs;

  List<Routine> get routines => [for (final program in programs) ...program.routines];

  static Program _programFrom(
    Map<String, dynamic> json,
    Map<String, Routine> routines,
    Map<String, Exercise> exercises,
  ) {
    final id = json['id'] as String;
    final owner = 'Program "$id"';
    final listed = <Routine>[];
    for (final routineId in (json['routines'] as List<dynamic>).cast<String>()) {
      final routine = routines[routineId];
      if (routine == null) {
        throw FormatException('$owner names unknown routine "$routineId"');
      }
      listed.add(routine);
    }
    if (listed.isEmpty) {
      throw FormatException('$owner has no routines');
    }
    final coverId = json['cover'] as String?;
    return Program(
      id: id,
      name: json['name'] as String,
      summary: json['summary'] as String,
      tone: _toneFrom(json['tone'] as String, owner),
      careNote: json['careNote'] as String,
      cover: coverId == null ? listed.first.cover : _coverFrom(coverId, exercises, owner),
      routines: List.unmodifiable(listed),
    );
  }

  static Exercise _exerciseFrom(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final equipmentName = json['equipment'] as String?;
    return Exercise(
      id: id,
      name: json['name'] as String,
      sided: json['sided'] as bool,
      cues: List.unmodifiable((json['cues'] as List<dynamic>).cast<String>()),
      voiceHint: json['voiceHint'] as String,
      equipment: equipmentName == null ? null : _equipmentFrom(equipmentName, id),
    );
  }

  static Equipment _equipmentFrom(String name, String exerciseId) {
    for (final equipment in Equipment.values) {
      if (equipment.name == name) {
        return equipment;
      }
    }
    throw FormatException('Exercise "$exerciseId" has unknown equipment "$name"');
  }

  static Routine _routineFrom(Map<String, dynamic> json, Map<String, Exercise> exercises) {
    final id = json['id'] as String;
    final owner = 'Routine "$id"';
    final coverId = json['cover'] as String?;
    final steps = [
      for (final entry in json['steps'] as List<dynamic>)
        _stepFrom(entry as Map<String, dynamic>, exercises, id),
    ];
    if (steps.isEmpty) {
      throw FormatException('Routine "$id" has no steps');
    }
    if (steps.every((step) => step.exercise.equipment != null)) {
      throw FormatException('Routine "$id" has no step that works without equipment');
    }
    return Routine(
      id: id,
      name: json['name'] as String,
      summary: json['summary'] as String,
      tone: _toneFrom(json['tone'] as String, owner),
      prepare: Duration(seconds: json['prepareSeconds'] as int),
      rest: Duration(seconds: json['restSeconds'] as int),
      switchSide: Duration(seconds: json['switchSeconds'] as int),
      steps: List.unmodifiable(steps),
      cover: coverId == null ? steps.first.exercise : _coverFrom(coverId, exercises, owner),
    );
  }

  static RoutineStep _stepFrom(
    Map<String, dynamic> json,
    Map<String, Exercise> exercises,
    String routineId,
  ) {
    final exerciseId = json['exercise'] as String;
    final exercise = exercises[exerciseId];
    if (exercise == null) {
      throw FormatException('Routine "$routineId" names unknown exercise "$exerciseId"');
    }
    final restSeconds = json['restSeconds'] as int?;
    return RoutineStep(
      exercise: exercise,
      work: Duration(seconds: json['seconds'] as int),
      restBefore: restSeconds == null ? null : Duration(seconds: restSeconds),
    );
  }

  static Exercise _coverFrom(String exerciseId, Map<String, Exercise> exercises, String owner) {
    final cover = exercises[exerciseId];
    if (cover == null) {
      throw FormatException('$owner names unknown cover "$exerciseId"');
    }
    return cover;
  }

  static RoutineTone _toneFrom(String name, String owner) {
    for (final tone in RoutineTone.values) {
      if (tone.name == name) {
        return tone;
      }
    }
    throw FormatException('$owner has unknown tone "$name"');
  }
}
