import 'package:flutter/foundation.dart';

import '../../voice/cue_director.dart';
import '../../voice/cue_player.dart';
import '../domain/session_engine.dart';
import '../domain/session_event.dart';
import '../domain/session_plan.dart';
import '../domain/session_snapshot.dart';

class SessionController extends ChangeNotifier {
  SessionController({
    required this.plan,
    required CuePlayer cuePlayer,
    CueDirector director = const CueDirector(),
  }) : _engine = SessionEngine(plan),
       _cuePlayer = cuePlayer,
       _director = director {
    _snapshot = _engine.snapshot;
  }

  final SessionPlan plan;
  final SessionEngine _engine;
  final CuePlayer _cuePlayer;
  final CueDirector _director;

  final ValueNotifier<double> _segmentProgress = ValueNotifier(0);
  final ValueNotifier<double> _exerciseProgress = ValueNotifier(0);
  late SessionSnapshot _snapshot;
  bool _disposed = false;

  SessionSnapshot get snapshot => _snapshot;

  ValueListenable<double> get segmentProgress => _segmentProgress;

  ValueListenable<double> get exerciseProgress => _exerciseProgress;

  Future<void> start() async {
    await _cuePlayer.preload(_director.clipsNeededBy(plan));
    if (_disposed) {
      return;
    }
    _apply(_engine.start());
  }

  void tick(Duration delta) {
    _apply(_engine.advance(delta));
  }

  void pause() {
    if (_snapshot.isPaused || _snapshot.isFinished) {
      return;
    }
    _engine.pause();
    _cuePlayer.stop();
    _refresh();
  }

  void resume() {
    _engine.resume();
    _refresh();
  }

  void skip() {
    _apply(_engine.skipToNextExercise());
  }

  void back() {
    _apply(_engine.restartOrPreviousExercise());
  }

  @override
  void dispose() {
    _disposed = true;
    _cuePlayer.stop();
    _segmentProgress.dispose();
    _exerciseProgress.dispose();
    super.dispose();
  }

  void _apply(List<SessionEvent> events) {
    for (final event in events) {
      final clips = _director.clipsFor(event);
      if (clips.isNotEmpty) {
        _cuePlayer.play(clips);
      }
    }
    _refresh();
  }

  void _refresh() {
    final previous = _snapshot;
    _snapshot = _engine.snapshot;
    _segmentProgress.value = _snapshot.progress;
    _exerciseProgress.value = _snapshot.exerciseProgress;
    if (_looksDifferent(previous, _snapshot)) {
      notifyListeners();
    }
  }

  bool _looksDifferent(SessionSnapshot before, SessionSnapshot after) {
    return before.segmentIndex != after.segmentIndex ||
        before.secondsLeft != after.secondsLeft ||
        before.isPaused != after.isPaused ||
        before.isFinished != after.isFinished;
  }
}
