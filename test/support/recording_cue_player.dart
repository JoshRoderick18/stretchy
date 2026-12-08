import 'package:stretchy/voice/cue_player.dart';

class RecordingCuePlayer implements CuePlayer {
  final List<List<String>> played = [];
  final Set<String> preloaded = {};
  int stops = 0;
  bool disposed = false;

  @override
  Future<void> preload(Iterable<String> clipIds) async {
    preloaded.addAll(clipIds);
  }

  @override
  void play(List<String> clipIds) {
    played.add(List.of(clipIds));
  }

  @override
  void stop() {
    stops++;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}
