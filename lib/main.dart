import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/motion_preserving_binding.dart';
import 'app/stretchy_app.dart';
import 'equipment/equipment_settings.dart';
import 'equipment/preferences_equipment_store.dart';
import 'routines/data/routine_catalog.dart';
import 'session/presentation/exercise_video.dart';
import 'voice/audio_cue_player.dart';

Future<void> main() async {
  MotionPreservingBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final catalog = RoutineCatalog.fromJson(
    await rootBundle.loadString('assets/routines/catalog.json'),
  );
  final equipment = await EquipmentSettings.load(PreferencesEquipmentStore());
  runApp(
    StretchyApp(
      catalog: catalog,
      equipment: equipment,
      createCuePlayer: AudioCuePlayer.new,
      videoBuilder: ExerciseVideo.create,
    ),
  );
}
