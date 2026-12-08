import 'dart:async';
import 'dart:collection';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'cue_director.dart';
import 'cue_player.dart';

class AudioCuePlayer implements CuePlayer {
  AudioCuePlayer() {
    _completions = _player.onPlayerComplete.listen(
      (_) => _playNext(),
      onError: (Object error) => debugPrint('Cue playback failed: $error'),
    );
  }

  final AudioPlayer _player = AudioPlayer();
  final Queue<String> _pending = Queue<String>();
  late final StreamSubscription<void> _completions;
  bool _disposed = false;
  int _generation = 0;

  static String assetOf(String clipId) {
    final folder = CueIds.soundEffects.contains(clipId) ? 'sfx' : 'voice';
    return '$folder/$clipId.mp3';
  }

  @override
  Future<void> preload(Iterable<String> clipIds) async {
    await Future.wait(clipIds.map(_warm));
  }

  @override
  void play(List<String> clipIds) {
    _generation++;
    _pending
      ..clear()
      ..addAll(clipIds);
    _playNext();
  }

  @override
  void stop() {
    _generation++;
    _pending.clear();
    if (!_disposed) {
      unawaited(_player.stop());
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _generation++;
    _pending.clear();
    await _completions.cancel();
    await _player.dispose();
  }

  Future<void> _warm(String clipId) async {
    try {
      await _player.audioCache.load(assetOf(clipId));
    } catch (error) {
      debugPrint('Cue "$clipId" is missing: $error');
    }
  }

  void _playNext() {
    if (_disposed || _pending.isEmpty) {
      return;
    }
    unawaited(_start(_pending.removeFirst(), _generation));
  }

  Future<void> _start(String clipId, int generation) async {
    try {
      await _player.setSource(AssetSource(assetOf(clipId)));
      if (_isStale(generation)) {
        return;
      }
      await _player.resume();
    } catch (error) {
      debugPrint('Cue "$clipId" could not play: $error');
      if (!_isStale(generation)) {
        _playNext();
      }
    }
  }

  bool _isStale(int generation) => _disposed || generation != _generation;
}
