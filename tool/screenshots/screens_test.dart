import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/app/stretchy_app.dart';
import 'package:stretchy/equipment/equipment_settings.dart';
import 'package:stretchy/routines/data/routine_catalog.dart';
import 'package:stretchy/routines/domain/exercise.dart';
import 'package:stretchy/routines/presentation/exercise_thumb.dart';

import '../../test/support/memory_equipment_store.dart';
import '../../test/support/real_fonts.dart';
import '../../test/support/recording_cue_player.dart';

const _pixelRatio = 2.0;
const _outputFolder = 'build/screenshots';
final _stage = GlobalKey();

Widget _stillVideo(Exercise exercise, {required bool mirrored, required bool playing}) {
  return ExerciseThumb(exercise: exercise, mirrored: mirrored);
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await _settle(tester);
}

Future<void> _wait(WidgetTester tester, int seconds) async {
  for (var second = 0; second < seconds; second++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_stage));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _pixelRatio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_outputFolder/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> _openApp(WidgetTester tester) async {
  debugDisableShadows = false;
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = _pixelRatio;
  final catalog = RoutineCatalog.fromJson(File('assets/routines/catalog.json').readAsStringSync());
  await tester.pumpWidget(const SizedBox.shrink());
  final context = tester.element(find.byType(SizedBox));
  await tester.runAsync(() async {
    for (final routine in catalog.routines) {
      for (final step in routine.steps) {
        await precacheImage(AssetImage(ExerciseMedia.thumbOf(step.exercise)), context);
      }
    }
  });
  await tester.pumpWidget(
    RepaintBoundary(
      key: _stage,
      child: StretchyApp(
        catalog: catalog,
        equipment: EquipmentSettings(MemoryEquipmentStore(), const {}),
        createCuePlayer: RecordingCuePlayer.new,
        videoBuilder: _stillVideo,
        today: () => DateTime(2026, 12, 7),
      ),
    ),
  );
  await _settle(tester);
}

void main() {
  setUpAll(loadRealFonts);

  testWidgets('renders every screen to $_outputFolder', (tester) async {
    try {
      await _openApp(tester);
      await _capture(tester, '01_home');

      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _capture(tester, '01_home_second_focused');
      await _press(tester, LogicalKeyboardKey.arrowLeft);

      await _press(tester, LogicalKeyboardKey.select);
      await _capture(tester, '02_program');

      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _capture(tester, '02_program_second_focused');
      await _press(tester, LogicalKeyboardKey.arrowLeft);

      await _press(tester, LogicalKeyboardKey.select);
      await _capture(tester, '03_routine_detail');

      await _press(tester, LogicalKeyboardKey.select);
      await _wait(tester, 4);
      await _capture(tester, '04_session_prepare');

      await _wait(tester, 6);
      await _settle(tester);
      await _capture(tester, '05_session_countdown');

      await _wait(tester, 14);
      await _capture(tester, '06_session_work');

      await _press(tester, LogicalKeyboardKey.select);
      await _capture(tester, '07_session_paused');
      await _press(tester, LogicalKeyboardKey.select);

      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _wait(tester, 5);
      await _capture(tester, '08_session_rest');

      await _wait(tester, 10 + 30 + 2);
      await _capture(tester, '09_session_switch_side');

      await _wait(tester, 20);
      await _capture(tester, '10_session_second_side');

      for (var exercise = 0; exercise < 9; exercise++) {
        await _press(tester, LogicalKeyboardKey.arrowRight);
      }
      await _settle(tester);
      await _capture(tester, '11_finish');

      await _press(tester, LogicalKeyboardKey.select);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _press(tester, LogicalKeyboardKey.select);
      await _capture(tester, '12_feet_program');

      await _press(tester, LogicalKeyboardKey.select);
      await _capture(tester, '13_feet_routine_detail');

      await _press(tester, LogicalKeyboardKey.select);
      await _wait(tester, 4);
      await _capture(tester, '14_feet_session_prepare');

      for (var exercise = 0; exercise < 9; exercise++) {
        await _press(tester, LogicalKeyboardKey.arrowRight);
      }
      await _wait(tester, 22);
      await _capture(tester, '15_feet_session_long_name');
    } finally {
      debugDisableShadows = true;
      tester.view.reset();
    }
  });

  testWidgets('renders the screens that change with the band switch', (tester) async {
    try {
      await _openApp(tester);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _press(tester, LogicalKeyboardKey.select);

      await _press(tester, LogicalKeyboardKey.arrowUp);
      await _capture(tester, '16_feet_program_switch_focused');

      await _press(tester, LogicalKeyboardKey.select);
      await _capture(tester, '17_feet_program_band_on');

      await _press(tester, LogicalKeyboardKey.arrowDown);
      await _press(tester, LogicalKeyboardKey.select);
      await _capture(tester, '18_feet_routine_detail_band_on');

      await _press(tester, LogicalKeyboardKey.select);
      for (var exercise = 0; exercise < 5; exercise++) {
        await _press(tester, LogicalKeyboardKey.arrowRight);
      }
      await _wait(tester, 22);
      await _capture(tester, '19_feet_session_band_exercise');
    } finally {
      debugDisableShadows = true;
      tester.view.reset();
    }
  });
}
