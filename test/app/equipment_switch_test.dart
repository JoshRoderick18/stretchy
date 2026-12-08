import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/app/stretchy_app.dart';
import 'package:stretchy/equipment/equipment_settings.dart';
import 'package:stretchy/routines/data/routine_catalog.dart';
import 'package:stretchy/routines/domain/equipment.dart';
import 'package:stretchy/routines/domain/exercise.dart';

import '../support/memory_equipment_store.dart';
import '../support/recording_cue_player.dart';

const _catalog = '''
{
  "exercises": [
    {"id": "stretch", "name": "Estiramiento", "sided": false, "cues": ["Uno"], "voiceHint": "Uno."},
    {"id": "band_pull", "name": "Inversión con banda", "sided": false, "equipment": "band",
     "cues": ["Dos"], "voiceHint": "Dos."},
    {"id": "balance", "name": "Equilibrio", "sided": false, "cues": ["Tres"], "voiceHint": "Tres."}
  ],
  "programs": [
    {"id": "back", "name": "Espalda", "summary": "Sin equipo", "tone": "sky",
     "careNote": "Suave.", "routines": ["plain"]},
    {"id": "feet", "name": "Pies", "summary": "Con banda", "tone": "leaf",
     "careNote": "Suave.", "routines": ["strength"]}
  ],
  "routines": [
    {
      "id": "plain", "name": "Movilidad", "summary": "", "tone": "sky",
      "prepareSeconds": 12, "restSeconds": 15, "switchSeconds": 6,
      "steps": [{"exercise": "stretch", "seconds": 30}, {"exercise": "balance", "seconds": 30}]
    },
    {
      "id": "strength", "name": "Fuerza", "summary": "", "tone": "leaf",
      "prepareSeconds": 12, "restSeconds": 15, "switchSeconds": 6,
      "steps": [
        {"exercise": "stretch", "seconds": 30},
        {"exercise": "band_pull", "seconds": 300},
        {"exercise": "balance", "seconds": 30}
      ]
    }
  ]
}
''';

const _settle = Duration(milliseconds: 400);

Widget _videoStub(Exercise exercise, {required bool mirrored, required bool playing}) {
  return Center(child: Text('video:${exercise.id}'));
}

Future<void> _openApp(WidgetTester tester, MemoryEquipmentStore store) async {
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    StretchyApp(
      catalog: RoutineCatalog.fromJson(_catalog),
      equipment: await EquipmentSettings.load(store),
      createCuePlayer: RecordingCuePlayer.new,
      videoBuilder: _videoStub,
      today: () => DateTime(2026, 12, 7),
    ),
  );
  await _settleFrames(tester);
}

Future<void> _settleFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(_settle);
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await _settleFrames(tester);
}

Future<void> _openFeetProgram(WidgetTester tester) async {
  await _press(tester, LogicalKeyboardKey.arrowRight);
  await _press(tester, LogicalKeyboardKey.select);
}

void main() {
  testWidgets('the program menu counts only the exercises the stored equipment allows', (
    tester,
  ) async {
    await _openApp(tester, MemoryEquipmentStore());

    expect(find.text('1 min'), findsNWidgets(2));
    expect(find.text('7 min'), findsNothing);
  });

  testWidgets('the program menu counts the band exercise once the band is owned', (tester) async {
    await _openApp(tester, MemoryEquipmentStore({Equipment.band}));

    expect(find.text('1 min'), findsOneWidget);
    expect(find.text('7 min'), findsOneWidget);
  });

  testWidgets('a program without band exercises shows no equipment switch', (tester) async {
    await _openApp(tester, MemoryEquipmentStore());

    await _press(tester, LogicalKeyboardKey.select);

    expect(find.text('Movilidad'), findsOneWidget);
    expect(find.text('Sin banda elástica'), findsNothing);
    expect(find.text('Con banda elástica'), findsNothing);
  });

  testWidgets('with the switch off a routine hides its band exercise', (tester) async {
    await _openApp(tester, MemoryEquipmentStore());

    await _openFeetProgram(tester);

    expect(find.text('Sin banda elástica'), findsOneWidget);
    expect(find.text('2 ejercicios'), findsOneWidget);
    expect(find.text('1 min'), findsOneWidget);

    await _press(tester, LogicalKeyboardKey.select);

    expect(find.text('Empezar'), findsOneWidget);
    expect(find.text('1 min'), findsOneWidget);
    expect(find.text('Estiramiento'), findsOneWidget);
    expect(find.text('Equilibrio'), findsOneWidget);
    expect(find.text('Inversión con banda'), findsNothing);
  });

  testWidgets('a session started with the switch off skips the band exercise', (tester) async {
    await _openApp(tester, MemoryEquipmentStore());
    await _openFeetProgram(tester);
    await _press(tester, LogicalKeyboardKey.select);
    await _press(tester, LogicalKeyboardKey.select);

    await _press(tester, LogicalKeyboardKey.arrowRight);

    expect(find.text('SIGUIENTE EJERCICIO'), findsOneWidget);
    expect(find.text('Equilibrio'), findsOneWidget);
    expect(find.text('Inversión con banda'), findsNothing);
  });

  testWidgets('the remote turns the switch on, which adds the band exercise and stores it', (
    tester,
  ) async {
    final store = MemoryEquipmentStore();
    await _openApp(tester, store);
    await _openFeetProgram(tester);

    await _press(tester, LogicalKeyboardKey.arrowUp);
    await _press(tester, LogicalKeyboardKey.select);

    expect(find.text('Con banda elástica'), findsOneWidget);
    expect(find.text('Sin banda elástica'), findsNothing);
    expect(find.text('3 ejercicios'), findsOneWidget);
    expect(find.text('7 min'), findsOneWidget);
    expect(store.stored, {Equipment.band});

    await _press(tester, LogicalKeyboardKey.arrowDown);
    await _press(tester, LogicalKeyboardKey.select);

    expect(find.text('Empezar'), findsOneWidget);
    expect(find.text('Inversión con banda'), findsOneWidget);
  });

  testWidgets('a stored choice shows the band exercise and the switch turns it off again', (
    tester,
  ) async {
    final store = MemoryEquipmentStore({Equipment.band});
    await _openApp(tester, store);
    await _openFeetProgram(tester);

    expect(find.text('Con banda elástica'), findsOneWidget);
    expect(find.text('3 ejercicios'), findsOneWidget);

    await _press(tester, LogicalKeyboardKey.arrowUp);
    await _press(tester, LogicalKeyboardKey.select);

    expect(find.text('Sin banda elástica'), findsOneWidget);
    expect(find.text('2 ejercicios'), findsOneWidget);
    expect(store.stored, isEmpty);
  });

  testWidgets('opening a program still focuses its first routine, not the switch', (tester) async {
    await _openApp(tester, MemoryEquipmentStore());
    await _openFeetProgram(tester);

    await _press(tester, LogicalKeyboardKey.select);

    expect(find.text('Empezar'), findsOneWidget);
    expect(find.text('Sin banda elástica'), findsNothing);
  });
}
