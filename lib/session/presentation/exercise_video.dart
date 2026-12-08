import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';

import '../../routines/domain/exercise.dart';
import '../../routines/presentation/exercise_thumb.dart';

class ExerciseVideo extends StatefulWidget {
  const ExerciseVideo({
    super.key,
    required this.exercise,
    required this.mirrored,
    required this.playing,
  });

  final Exercise exercise;
  final bool mirrored;
  final bool playing;

  static Widget create(Exercise exercise, {required bool mirrored, required bool playing}) {
    return ExerciseVideo(exercise: exercise, mirrored: mirrored, playing: playing);
  }

  @override
  State<ExerciseVideo> createState() => _ExerciseVideoState();
}

class _ExerciseVideoState extends State<ExerciseVideo> with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  int _generation = 0;
  bool _releasedInBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _releaseForBackground();
    } else if (state == AppLifecycleState.resumed && _releasedInBackground) {
      _releasedInBackground = false;
      unawaited(_load());
    }
  }

  @override
  void didUpdateWidget(ExerciseVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_releasedInBackground) {
      return;
    }
    if (oldWidget.exercise.id != widget.exercise.id) {
      unawaited(_load());
    } else if (oldWidget.playing != widget.playing) {
      _syncPlayback();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _generation++;
    unawaited(_controller?.dispose());
    super.dispose();
  }

  void _releaseForBackground() {
    _releasedInBackground = true;
    _generation++;
    final controller = _controller;
    if (controller == null) {
      return;
    }
    setState(() => _controller = null);
    unawaited(controller.dispose());
  }

  Future<void> _load() async {
    final generation = ++_generation;
    final previous = _controller;
    _controller = null;
    await previous?.dispose();
    if (!mounted || generation != _generation) {
      return;
    }
    final controller = VideoPlayerController.asset(
      ExerciseMedia.videoOf(widget.exercise),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0);
    } catch (error) {
      debugPrint('Video for "${widget.exercise.id}" could not load: $error');
      await controller.dispose();
      return;
    }
    if (!mounted || generation != _generation) {
      await controller.dispose();
      return;
    }
    setState(() => _controller = controller);
    _syncPlayback();
  }

  void _syncPlayback() {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    unawaited(widget.playing ? controller.play() : controller.pause());
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Transform.flip(
      flipX: widget.mirrored,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExerciseThumb(exercise: widget.exercise),
          if (controller != null)
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: controller.value.size.width,
                height: controller.value.size.height,
                child: VideoPlayer(controller),
              ),
            ),
        ],
      ),
    );
  }
}
