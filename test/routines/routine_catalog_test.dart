import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/routines/data/routine_catalog.dart';
import 'package:stretchy/routines/domain/equipment.dart';
import 'package:stretchy/routines/domain/routine.dart';

const _fixture = '''
{
  "exercises": [
    {"id": "bridge", "name": "Puente", "sided": false, "cues": ["Sube", "Baja"], "voiceHint": "Boca arriba."},
    {"id": "knee", "name": "Rodilla", "sided": true, "cues": ["Lleva"], "voiceHint": "Una rodilla."}
  ],
  "programs": [
    {
      "id": "back", "name": "Espalda", "summary": "Zona lumbar", "tone": "sky", "cover": "bridge",
      "careNote": "Sin dolor.", "routines": ["daily"]
    }
  ],
  "routines": [
    {
      "id": "daily", "name": "Diaria", "summary": "Completa", "tone": "leaf", "cover": "knee",
      "prepareSeconds": 12, "restSeconds": 15, "switchSeconds": 6,
      "steps": [
        {"exercise": "bridge", "seconds": 60},
        {"exercise": "knee", "seconds": 30, "restSeconds": 20}
      ]
    }
  ]
}
''';

String _routineJson(String id) {
  return '''
    {
      "id": "$id", "name": "Rutina $id", "summary": "", "tone": "sky",
      "prepareSeconds": 12, "restSeconds": 15, "switchSeconds": 6,
      "steps": [{"exercise": "bridge", "seconds": 60}]
    }''';
}

final _twoPrograms =
    '''
{
  "exercises": [
    {"id": "bridge", "name": "Puente", "sided": false, "cues": ["Sube"], "voiceHint": "Boca arriba."},
    {"id": "knee", "name": "Rodilla", "sided": true, "cues": ["Lleva"], "voiceHint": "Una rodilla."}
  ],
  "programs": [
    {
      "id": "feet", "name": "Pies", "summary": "Planta y arco", "tone": "coral", "cover": "knee",
      "careNote": "Sin dolor en el talón.", "routines": ["short", "daily"]
    },
    {
      "id": "back", "name": "Espalda", "summary": "Zona lumbar", "tone": "sky",
      "careNote": "Sin dolor.", "routines": ["long"]
    }
  ],
  "routines": [
${_routineJson('daily')},
${_routineJson('short')},
${_routineJson('long')}
  ]
}
''';

void main() {
  test('parses routines with their exercises, durations and tone', () {
    final catalog = RoutineCatalog.fromJson(_fixture);

    final routine = catalog.routines.single;
    expect(routine.id, 'daily');
    expect(routine.name, 'Diaria');
    expect(routine.summary, 'Completa');
    expect(routine.tone, RoutineTone.leaf);
    expect(routine.prepare, const Duration(seconds: 12));
    expect(routine.rest, const Duration(seconds: 15));
    expect(routine.switchSide, const Duration(seconds: 6));
    expect(routine.steps, hasLength(2));
    expect(routine.cover.id, 'knee');

    final bridge = routine.steps.first;
    expect(bridge.exercise.name, 'Puente');
    expect(bridge.exercise.sided, isFalse);
    expect(bridge.exercise.cues, ['Sube', 'Baja']);
    expect(bridge.exercise.voiceHint, 'Boca arriba.');
    expect(bridge.work, const Duration(seconds: 60));
    expect(bridge.restBefore, isNull);

    final knee = routine.steps.last;
    expect(knee.exercise.sided, isTrue);
    expect(knee.work, const Duration(seconds: 30));
    expect(knee.restBefore, const Duration(seconds: 20));
  });

  test('rejects a step that names an unknown exercise', () {
    final broken = _fixture.replaceFirst('"exercise": "knee"', '"exercise": "ghost"');

    expect(() => RoutineCatalog.fromJson(broken), throwsFormatException);
  });

  test('a routine without a cover uses its first exercise', () {
    final plain = _fixture.replaceFirst(' "cover": "knee",', '');

    expect(RoutineCatalog.fromJson(plain).routines.single.cover.id, 'bridge');
  });

  test('rejects a routine without steps', () {
    const empty = '''
{
  "exercises": [],
  "programs": [
    {"id": "back", "name": "Espalda", "summary": "", "tone": "sky", "careNote": "", "routines": ["none"]}
  ],
  "routines": [
    {"id": "none", "name": "Vacía", "summary": "", "tone": "sky",
     "prepareSeconds": 10, "restSeconds": 10, "switchSeconds": 5, "steps": []}
  ]
}
''';

    expect(() => RoutineCatalog.fromJson(empty), throwsFormatException);
  });

  test('parses the equipment an exercise needs', () {
    final withBand = _fixture.replaceFirst('"id": "knee",', '"id": "knee", "equipment": "band",');

    final steps = RoutineCatalog.fromJson(withBand).routines.single.steps;

    expect(steps.first.exercise.equipment, isNull);
    expect(steps.last.exercise.equipment, Equipment.band);
  });

  test('rejects an exercise with unknown equipment', () {
    final broken = _fixture.replaceFirst('"id": "knee",', '"id": "knee", "equipment": "rope",');

    expect(() => RoutineCatalog.fromJson(broken), throwsFormatException);
  });

  test('rejects a routine whose every step needs equipment', () {
    final broken = _fixture
        .replaceFirst('"id": "knee",', '"id": "knee", "equipment": "band",')
        .replaceFirst('"id": "bridge",', '"id": "bridge", "equipment": "band",');

    expect(() => RoutineCatalog.fromJson(broken), throwsFormatException);
  });

  test('groups routines into programs in the listed order', () {
    final catalog = RoutineCatalog.fromJson(_twoPrograms);

    expect(catalog.programs.map((program) => program.id), ['feet', 'back']);

    final feet = catalog.programs.first;
    expect(feet.name, 'Pies');
    expect(feet.summary, 'Planta y arco');
    expect(feet.tone, RoutineTone.coral);
    expect(feet.cover.id, 'knee');
    expect(feet.careNote, 'Sin dolor en el talón.');
    expect(feet.routines.map((routine) => routine.id), ['short', 'daily']);

    expect(catalog.programs.last.routines.map((routine) => routine.id), ['long']);
    expect(catalog.routines.map((routine) => routine.id), ['short', 'daily', 'long']);
  });

  test('a program without a cover uses the cover of its first routine', () {
    final plain = _twoPrograms.replaceFirst(' "cover": "knee",', '');

    expect(RoutineCatalog.fromJson(plain).programs.first.cover.id, 'bridge');
  });

  test('rejects a program that names an unknown routine', () {
    final broken = _twoPrograms.replaceFirst('["long"]', '["ghost"]');

    expect(() => RoutineCatalog.fromJson(broken), throwsFormatException);
  });

  test('rejects a program without routines', () {
    final broken = _twoPrograms.replaceFirst('["short", "daily"]', '[]');

    expect(() => RoutineCatalog.fromJson(broken), throwsFormatException);
  });

  test('rejects a routine that no program lists', () {
    final broken = _twoPrograms.replaceFirst('["short", "daily"]', '["short"]');

    expect(() => RoutineCatalog.fromJson(broken), throwsFormatException);
  });

  test('the bundled catalog keeps the back program with its three routines', () {
    final source = File('assets/routines/catalog.json').readAsStringSync();

    final back = RoutineCatalog.fromJson(source).programs.first;

    expect(back.id, 'back');
    expect(back.routines.map((routine) => routine.id), ['daily', 'short_break', 'gentle']);
    expect(back.routines.first.steps, hasLength(10));
  });

  test('the bundled catalog offers the feet program with its three routines', () {
    final source = File('assets/routines/catalog.json').readAsStringSync();

    final catalog = RoutineCatalog.fromJson(source);

    expect(catalog.programs.map((program) => program.id), ['back', 'feet']);
    expect(catalog.programs.last.routines.map((routine) => routine.id), [
      'feet_full',
      'plantar_stretch',
      'arch_hips',
    ]);
  });

  test('the bundled feet program hides its band exercise until the band is owned', () {
    final source = File('assets/routines/catalog.json').readAsStringSync();

    final programs = RoutineCatalog.fromJson(source).programs;
    final feet = programs.last;
    List<String> withBandExercise(Set<Equipment> owned) => [
      for (final routine in feet.availableWith(owned).routines)
        if (routine.steps.any((step) => step.exercise.id == 'band_inversion')) routine.id,
    ];

    expect(programs.first.equipment, isEmpty);
    expect(feet.equipment, {Equipment.band});
    expect(withBandExercise(const {}), isEmpty);
    expect(withBandExercise(const {Equipment.band}), ['feet_full', 'arch_hips']);
    expect(
      feet.availableWith(const {}).routines.map((routine) => routine.steps.length),
      [12, 5, 9],
    );
    expect(
      feet.availableWith(const {Equipment.band}).routines.map((routine) => routine.steps.length),
      [13, 5, 10],
    );
  });
}
