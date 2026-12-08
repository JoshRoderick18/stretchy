import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/app/stretchy_app.dart';
import 'package:stretchy/equipment/equipment_settings.dart';
import 'package:stretchy/routines/data/routine_catalog.dart';
import 'package:stretchy/routines/domain/exercise.dart';

import '../support/memory_equipment_store.dart';
import '../support/recording_cue_player.dart';

const _settle = Duration(milliseconds: 400);
const _oneSecond = Duration(seconds: 1);

Widget _videoStub(Exercise exercise, {required bool mirrored, required bool playing}) {
  final side = mirrored ? 'mirrored' : 'plain';
  final motion = playing ? 'playing' : 'still';
  return Center(child: Text('video:${exercise.id}:$side:$motion'));
}

Future<RecordingCuePlayer> _openApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final cuePlayer = RecordingCuePlayer();
  final catalog = RoutineCatalog.fromJson(
    File('assets/routines/catalog.json').readAsStringSync(),
  );
  await tester.pumpWidget(
    StretchyApp(
      catalog: catalog,
      equipment: EquipmentSettings(MemoryEquipmentStore(), const {}),
      createCuePlayer: () => cuePlayer,
      videoBuilder: _videoStub,
      today: () => DateTime(2026, 12, 7),
    ),
  );
  await _settleFrames(tester);
  return cuePlayer;
}

Future<void> _settleFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(_settle);
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await _settleFrames(tester);
}

Future<void> _wait(WidgetTester tester, int seconds) async {
  for (var second = 0; second < seconds; second++) {
    await tester.pump(_oneSecond);
  }
}

Future<void> _openBackProgram(WidgetTester tester) async {
  await _press(tester, LogicalKeyboardKey.select);
}

Future<void> _startDailyRoutine(WidgetTester tester) async {
  await _openBackProgram(tester);
  await _press(tester, LogicalKeyboardKey.select);
  await _press(tester, LogicalKeyboardKey.select);
}

void main() {
  testWidgets('the home offers the programs and the date, not the routines', (tester) async {
    await _openApp(tester);

    expect(find.text('Espalda y ciática'), findsOneWidget);
    expect(find.text('Pies y pisada'), findsOneWidget);
    expect(find.text('Lunes 7 de diciembre'), findsOneWidget);
    expect(find.text('Rutina diaria'), findsNothing);
  });

  testWidgets('the second program lists only its own routines', (tester) async {
    await _openApp(tester);

    await _press(tester, LogicalKeyboardKey.arrowRight);
    await _press(tester, LogicalKeyboardKey.select);

    expect(find.text('Sesión completa'), findsOneWidget);
    expect(find.text('Fascia plantar'), findsOneWidget);
    expect(find.text('Pisada y caderas'), findsOneWidget);
    expect(find.text('Rutina diaria'), findsNothing);
  });

  testWidgets('opening a program lists its routines and back returns to the programs', (
    tester,
  ) async {
    await _openApp(tester);

    await _openBackProgram(tester);

    expect(find.text('Rutina diaria'), findsOneWidget);
    expect(find.text('Pausa corta'), findsOneWidget);
    expect(find.text('Día suave'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await _settleFrames(tester);

    expect(find.text('Rutina diaria'), findsNothing);
    expect(find.text('Espalda y ciática'), findsOneWidget);
  });

  testWidgets('the remote picks a routine and opens its details', (tester) async {
    await _openApp(tester);
    await _openBackProgram(tester);

    await _press(tester, LogicalKeyboardKey.arrowRight);
    await _press(tester, LogicalKeyboardKey.select);

    expect(find.text('Empezar'), findsOneWidget);
    expect(find.text('Gato y vaca'), findsOneWidget);
    expect(find.text('30 s por lado'), findsWidgets);
    expect(find.text('Rutina diaria'), findsNothing);
  });

  testWidgets('starting a routine announces and shows the first exercise', (tester) async {
    final cuePlayer = await _openApp(tester);

    await _startDailyRoutine(tester);

    expect(find.text('PRIMER EJERCICIO'), findsOneWidget);
    expect(find.text('Inclinación pélvica'), findsOneWidget);
    expect(find.text('Prepárate'), findsOneWidget);
    expect(find.text('video:pelvic_tilt:plain:playing'), findsOneWidget);
    expect(cuePlayer.played.first, ['first_exercise', 'name_pelvic_tilt', 'hint_pelvic_tilt']);
  });

  testWidgets('the last seconds of a lead-in count down on screen and by voice', (tester) async {
    final cuePlayer = await _openApp(tester);
    await _startDailyRoutine(tester);
    cuePlayer.played.clear();

    await _wait(tester, 9);

    expect(find.byKey(const Key('lead-in-countdown')), findsOneWidget);
    expect(cuePlayer.played, [
      ['starting_in_three'],
    ]);

    await _wait(tester, 3);

    expect(find.byKey(const Key('lead-in-countdown')), findsNothing);
    expect(find.text('En marcha'), findsOneWidget);
    expect(find.text('EJERCICIO 1 DE 10'), findsOneWidget);
    expect(cuePlayer.played.last, ['go']);
  });

  testWidgets('OK pauses the session and the overlay resumes it', (tester) async {
    final cuePlayer = await _openApp(tester);
    await _startDailyRoutine(tester);

    await _press(tester, LogicalKeyboardKey.select);

    expect(find.text('En pausa'), findsOneWidget);
    expect(find.text('video:pelvic_tilt:plain:still'), findsOneWidget);
    expect(cuePlayer.stops, greaterThanOrEqualTo(1));

    await _press(tester, LogicalKeyboardKey.select);

    expect(find.text('En pausa'), findsNothing);
    expect(find.text('video:pelvic_tilt:plain:playing'), findsOneWidget);
  });

  testWidgets('right skips to the next exercise and left goes back', (tester) async {
    await _openApp(tester);
    await _startDailyRoutine(tester);

    await _press(tester, LogicalKeyboardKey.arrowRight);

    expect(find.text('SIGUIENTE EJERCICIO'), findsOneWidget);
    expect(find.text('Rodilla al pecho'), findsOneWidget);
    expect(find.text('Descanso'), findsOneWidget);

    await _press(tester, LogicalKeyboardKey.arrowLeft);

    expect(find.text('Inclinación pélvica'), findsOneWidget);
  });

  testWidgets('a sided exercise announces the switch and mirrors the video', (tester) async {
    final cuePlayer = await _openApp(tester);
    await _startDailyRoutine(tester);
    await _press(tester, LogicalKeyboardKey.arrowRight);

    await _wait(tester, 15 + 30);

    expect(find.text('Cambio de lado'), findsOneWidget);
    expect(find.text('Lado 2 de 2'), findsOneWidget);
    expect(find.text('video:knee_to_chest:mirrored:playing'), findsOneWidget);
    expect(cuePlayer.played, contains(equals(['switch_side'])));
  });

  testWidgets('finishing a routine shows the finish screen and returns home', (tester) async {
    final cuePlayer = await _openApp(tester);
    await _openBackProgram(tester);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    await _press(tester, LogicalKeyboardKey.select);
    await _press(tester, LogicalKeyboardKey.select);

    for (var exercise = 0; exercise < 4; exercise++) {
      await _press(tester, LogicalKeyboardKey.arrowRight);
    }
    await _settleFrames(tester);

    expect(find.text('¡Rutina completa!'), findsOneWidget);
    expect(cuePlayer.played.last, ['finish', 'routine_complete']);

    await _press(tester, LogicalKeyboardKey.select);

    expect(find.text('Espalda y ciática'), findsOneWidget);
    expect(find.text('¡Rutina completa!'), findsNothing);
  });

  testWidgets('holding OK on the home opens the program but not a routine', (tester) async {
    await _openApp(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
    await _settleFrames(tester);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
    await _settleFrames(tester);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
    await _settleFrames(tester);

    expect(find.text('Rutina diaria'), findsOneWidget);
    expect(find.text('Empezar'), findsNothing);
  });

  testWidgets('holding OK opens the routine but does not start it', (tester) async {
    await _openApp(tester);
    await _openBackProgram(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
    await _settleFrames(tester);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
    await _settleFrames(tester);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
    await _settleFrames(tester);

    expect(find.text('Empezar'), findsOneWidget);
    expect(find.text('PRIMER EJERCICIO'), findsNothing);
  });

  testWidgets('leaving the app pauses the session', (tester) async {
    await _openApp(tester);
    await _startDailyRoutine(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await _settleFrames(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _settleFrames(tester);

    expect(find.text('En pausa'), findsOneWidget);
  });

  testWidgets('back opens the pause overlay and "Salir" leaves the session', (tester) async {
    await _openApp(tester);
    await _startDailyRoutine(tester);

    await tester.binding.handlePopRoute();
    await _settleFrames(tester);

    expect(find.text('En pausa'), findsOneWidget);

    await _press(tester, LogicalKeyboardKey.arrowRight);
    await _press(tester, LogicalKeyboardKey.select);

    expect(find.text('En pausa'), findsNothing);
    expect(find.text('Empezar'), findsOneWidget);
  });
}
