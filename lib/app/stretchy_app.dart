import 'package:flutter/material.dart';

import '../design/app_text.dart';
import '../design/design_canvas.dart';
import '../design/palette.dart';
import '../design/remote_keys.dart';
import '../equipment/equipment_scope.dart';
import '../equipment/equipment_settings.dart';
import '../home/home_screen.dart';
import '../routines/data/routine_catalog.dart';
import '../session/presentation/session_scope.dart';

class StretchyApp extends StatelessWidget {
  const StretchyApp({
    super.key,
    required this.catalog,
    required this.equipment,
    required this.createCuePlayer,
    required this.videoBuilder,
    this.today = DateTime.now,
  });

  final RoutineCatalog catalog;
  final EquipmentSettings equipment;
  final CuePlayerFactory createCuePlayer;
  final ExerciseVideoBuilder videoBuilder;
  final DateTime Function() today;

  @override
  Widget build(BuildContext context) {
    return EquipmentScope(
      settings: equipment,
      child: SessionScope(
        createCuePlayer: createCuePlayer,
        videoBuilder: videoBuilder,
        child: MaterialApp(
          title: 'Stretchy',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: AppText.family,
            scaffoldBackgroundColor: Palette.skyBottom,
            colorScheme: ColorScheme.fromSeed(seedColor: Palette.focus),
          ),
          builder: (context, child) => DesignCanvas(child: HeldConfirmGuard(child: child!)),
          home: HomeScreen(programs: catalog.programs, today: today),
        ),
      ),
    );
  }
}
