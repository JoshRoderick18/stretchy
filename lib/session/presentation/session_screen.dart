import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../design/controls.dart';
import '../../design/remote_keys.dart';
import '../../design/soft_background.dart';
import '../../routines/domain/routine.dart';
import '../../voice/cue_player.dart';
import '../application/session_controller.dart';
import '../domain/session_plan.dart';
import 'finish_view.dart';
import 'pause_overlay.dart';
import 'session_scope.dart';
import 'session_view.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key, required this.routine});

  final Routine routine;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final FocusNode _focus = FocusNode(debugLabel: 'session');
  late final CuePlayer _cuePlayer;
  late final SessionController _controller;
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cuePlayer = SessionScope.of(context).createCuePlayer();
    _controller = SessionController(
      plan: SessionPlan.fromRoutine(widget.routine),
      cuePlayer: _cuePlayer,
    );
    _ticker = createTicker(_onTick);
    unawaited(_begin());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _controller.dispose();
    unawaited(_cuePlayer.dispose());
    _focus.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _controller.pause();
    }
  }

  Future<void> _begin() async {
    await _controller.start();
    if (mounted) {
      unawaited(_ticker.start());
    }
  }

  void _onTick(Duration elapsed) {
    final delta = elapsed - _lastElapsed;
    _lastElapsed = elapsed;
    _controller.tick(delta);
  }

  void _resume() {
    _controller.resume();
    _focus.requestFocus();
  }

  void _togglePause() {
    if (_controller.snapshot.isPaused) {
      _resume();
    } else {
      _controller.pause();
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final snapshot = _controller.snapshot;
    if (event is! KeyDownEvent || snapshot.isPaused || snapshot.isFinished) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (RemoteKeys.confirm.contains(key) || RemoteKeys.playPause.contains(key)) {
      _controller.pause();
      return KeyEventResult.handled;
    }
    if (RemoteKeys.next.contains(key)) {
      _controller.skip();
      return KeyEventResult.handled;
    }
    if (RemoteKeys.previous.contains(key)) {
      _controller.back();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _goHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _repeat() {
    Navigator.of(context).pushReplacement(
      SoftPageRoute<void>(builder: (context) => SessionScreen(routine: widget.routine)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) {
        final snapshot = _controller.snapshot;
        return PopScope(
          canPop: snapshot.isFinished,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _togglePause();
            }
          },
          child: Focus(
            focusNode: _focus,
            autofocus: true,
            skipTraversal: true,
            onKeyEvent: _onKey,
            child: snapshot.isFinished
                ? FinishView(routine: widget.routine, onHome: _goHome, onRepeat: _repeat)
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      const SoftBackground(animated: false),
                      SessionView(
                        routine: widget.routine,
                        snapshot: snapshot,
                        segmentProgress: _controller.segmentProgress,
                        exerciseProgress: _controller.exerciseProgress,
                      ),
                      if (snapshot.isPaused)
                        PauseOverlay(
                          onResume: _resume,
                          onExit: () => Navigator.of(context).pop(),
                        ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
