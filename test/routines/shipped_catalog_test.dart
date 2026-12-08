import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/routines/data/routine_catalog.dart';
import 'package:stretchy/routines/presentation/exercise_thumb.dart';
import 'package:stretchy/session/domain/session_plan.dart';
import 'package:stretchy/voice/audio_cue_player.dart';
import 'package:stretchy/voice/cue_director.dart';

void main() {
  final catalog = RoutineCatalog.fromJson(
    File('assets/routines/catalog.json').readAsStringSync(),
  );
  final clipsAreBuilt = Directory(
    'assets/videos',
  ).listSync().any((entry) => entry.path.endsWith('.mp4'));
  final voiceIsBuilt = Directory(
    'assets/voice',
  ).listSync().any((entry) => entry.path.endsWith('.mp3'));

  test(
    'every cue a shipped routine can play exists as an audio file',
    () {
      for (final routine in catalog.routines) {
        final needed = const CueDirector().clipsNeededBy(SessionPlan.fromRoutine(routine));
        for (final clipId in needed) {
          expect(
            File('assets/${AudioCuePlayer.assetOf(clipId)}').existsSync(),
            isTrue,
            reason: '${routine.id} needs $clipId',
          );
        }
      }
    },
    skip: voiceIsBuilt ? false : 'Run tool/voice/build_voice.py voice to build the voice clips',
  );

  test(
    'every exercise of a shipped routine has its video and its thumbnail',
    () {
      for (final routine in catalog.routines) {
        for (final step in routine.steps) {
          final exercise = step.exercise;
          expect(File(ExerciseMedia.videoOf(exercise)).existsSync(), isTrue, reason: exercise.id);
          expect(File(ExerciseMedia.thumbOf(exercise)).existsSync(), isTrue, reason: exercise.id);
        }
      }
    },
    skip: clipsAreBuilt ? false : 'Run tool/media/build_clips.py to build the clips',
  );

  test(
    'every clip has sides in multiples of 64 so the TV decoder adds no padding rows',
    () {
      for (final routine in catalog.routines) {
        for (final step in routine.steps) {
          final size = videoSizeOf(File(ExerciseMedia.videoOf(step.exercise)));
          expect(size.width % decoderBlock, 0, reason: '${step.exercise.id} is ${size.width} wide');
          expect(size.height % decoderBlock, 0, reason: '${step.exercise.id} is ${size.height} tall');
        }
      }
    },
    skip: clipsAreBuilt ? false : 'Run tool/media/build_clips.py to build the clips',
  );
}

const decoderBlock = 64;

({int width, int height}) videoSizeOf(File clip) {
  final bytes = clip.readAsBytesSync();
  final typeAt = _indexOf(bytes, 'tkhd'.codeUnits);
  final boxStart = typeAt - 4;
  final boxSize = ByteData.sublistView(bytes, boxStart, typeAt).getUint32(0);
  final sides = ByteData.sublistView(bytes, boxStart + boxSize - 8, boxStart + boxSize);
  return (width: sides.getUint32(0) >> 16, height: sides.getUint32(4) >> 16);
}

int _indexOf(Uint8List bytes, List<int> pattern) {
  for (var start = 0; start <= bytes.length - pattern.length; start++) {
    var matches = true;
    for (var offset = 0; offset < pattern.length && matches; offset++) {
      matches = bytes[start + offset] == pattern[offset];
    }
    if (matches) {
      return start;
    }
  }
  throw StateError('No track header found');
}
