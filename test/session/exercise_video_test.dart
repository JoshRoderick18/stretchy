import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/session/presentation/exercise_video.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../support/fake_video_player_platform.dart';
import '../support/fixtures.dart';

void main() {
  late FakeVideoPlayerPlatform platform;

  setUp(() {
    platform = FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = platform;
  });

  Future<void> settle(WidgetTester tester) async {
    for (var turn = 0; turn < 8; turn++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  Future<void> showVideoOf(WidgetTester tester, String exerciseId) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 320,
            height: 180,
            child: ExerciseVideo(exercise: exerciseNamed(exerciseId), mirrored: false, playing: true),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> removeVideo(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }

  Future<void> sendAppToBackground(WidgetTester tester) async {
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
  }

  Future<void> bringAppBack(WidgetTester tester) async {
    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
  }

  testWidgets('plays the video of the exercise', (tester) async {
    await showVideoOf(tester, 'bridge');

    expect(platform.alive, hasLength(1));
    expect(platform.playing, platform.alive.toSet());

    await removeVideo(tester);
    expect(platform.alive, isEmpty);
  });

  testWidgets('releases the old video when the exercise changes', (tester) async {
    await showVideoOf(tester, 'bridge');

    await showVideoOf(tester, 'knee');

    expect(platform.created, hasLength(2));
    expect(platform.alive, [platform.created.last]);

    await removeVideo(tester);
  });

  testWidgets('releases the video decoder when the app goes to the background', (tester) async {
    await showVideoOf(tester, 'bridge');

    await sendAppToBackground(tester);
    final aliveInBackground = List<int>.of(platform.alive);
    await bringAppBack(tester);
    await removeVideo(tester);

    expect(aliveInBackground, isEmpty);
  });

  testWidgets('loads and plays the video again when the app comes back', (tester) async {
    await showVideoOf(tester, 'bridge');
    await sendAppToBackground(tester);

    await bringAppBack(tester);
    final aliveAfterReturn = List<int>.of(platform.alive);
    final playingAfterReturn = Set<int>.of(platform.playing);
    await removeVideo(tester);

    expect(aliveAfterReturn, hasLength(1));
    expect(playingAfterReturn, aliveAfterReturn.toSet());
  });

  testWidgets('does not load a second video when the app was never in the background', (tester) async {
    await showVideoOf(tester, 'bridge');

    await bringAppBack(tester);
    await removeVideo(tester);

    expect(platform.created, hasLength(1));
  });
}
