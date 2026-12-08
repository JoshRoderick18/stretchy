import 'package:flutter/widgets.dart';

import '../../routines/domain/exercise.dart';
import '../../voice/cue_player.dart';

typedef CuePlayerFactory = CuePlayer Function();

typedef ExerciseVideoBuilder =
    Widget Function(Exercise exercise, {required bool mirrored, required bool playing});

class SessionScope extends InheritedWidget {
  const SessionScope({
    super.key,
    required this.createCuePlayer,
    required this.videoBuilder,
    required super.child,
  });

  final CuePlayerFactory createCuePlayer;
  final ExerciseVideoBuilder videoBuilder;

  static SessionScope of(BuildContext context) {
    return context.getInheritedWidgetOfExactType<SessionScope>()!;
  }

  @override
  bool updateShouldNotify(SessionScope oldWidget) => false;
}
