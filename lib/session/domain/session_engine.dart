import 'segment.dart';
import 'session_event.dart';
import 'session_plan.dart';
import 'session_snapshot.dart';

class SessionEngine {
  SessionEngine(this.plan);

  final SessionPlan plan;

  int _index = 0;
  Duration _elapsed = Duration.zero;
  bool _started = false;
  bool _paused = false;
  bool _finished = false;

  Segment get _segment => plan.segments[_index];

  bool get _isRunning => _started && !_paused && !_finished;

  SessionSnapshot get snapshot {
    final nextIndex = _segment.exerciseIndex + 1;
    return SessionSnapshot(
      segment: _segment,
      segmentIndex: _index,
      elapsed: _elapsed,
      isPaused: _paused,
      isFinished: _finished,
      exerciseCount: plan.exerciseCount,
      nextExercise: nextIndex < plan.exerciseCount ? plan.routine.steps[nextIndex].exercise : null,
      remainingTotal: _finished ? Duration.zero : plan.durationFrom(_index) - _elapsed,
      exerciseProgress: _exerciseProgress(),
    );
  }

  double _exerciseProgress() {
    var total = Duration.zero;
    var done = _elapsed;
    for (var index = 0; index < plan.segments.length; index++) {
      final segment = plan.segments[index];
      if (segment.exerciseIndex != _segment.exerciseIndex) {
        continue;
      }
      total += segment.duration;
      if (index < _index) {
        done += segment.duration;
      }
    }
    return done.inMicroseconds / total.inMicroseconds;
  }

  List<SessionEvent> start() {
    if (_started) {
      return const [];
    }
    _started = true;
    return [SegmentStarted(_segment)];
  }

  void pause() {
    _paused = true;
  }

  void resume() {
    _paused = false;
  }

  List<SessionEvent> advance(Duration delta) {
    final events = <SessionEvent>[];
    var pending = delta;
    while (_isRunning && pending > Duration.zero) {
      final before = _segment.duration - _elapsed;
      final step = pending < before ? pending : before;
      final after = before - step;
      events.addAll(_secondsCrossed(before, after));
      _elapsed += step;
      pending -= step;
      if (after == Duration.zero) {
        events.add(_enterNextSegment());
      }
    }
    return events;
  }

  List<SessionEvent> skipToNextExercise() {
    if (!_started || _finished) {
      return const [];
    }
    final nextExercise = _segment.exerciseIndex + 1;
    if (nextExercise >= plan.exerciseCount) {
      return [_finish()];
    }
    return [_jumpTo(plan.leadInIndexOf(nextExercise))];
  }

  List<SessionEvent> restartOrPreviousExercise() {
    if (!_started || _finished) {
      return const [];
    }
    final current = _segment.exerciseIndex;
    final target = _segment.isLeadIn && current > 0 ? current - 1 : current;
    return [_jumpTo(plan.leadInIndexOf(target))];
  }

  Iterable<SessionEvent> _secondsCrossed(Duration before, Duration after) sync* {
    const second = Duration.microsecondsPerSecond;
    final highest = (before.inMicroseconds - 1) ~/ second;
    final lowest = (after.inMicroseconds + second - 1) ~/ second;
    for (var seconds = highest; seconds >= lowest && seconds >= 1; seconds--) {
      yield SecondsLeft(_segment, seconds);
    }
  }

  SessionEvent _enterNextSegment() {
    if (_index + 1 >= plan.segments.length) {
      return _finish();
    }
    return _jumpTo(_index + 1);
  }

  SessionEvent _jumpTo(int segmentIndex) {
    _index = segmentIndex;
    _elapsed = Duration.zero;
    return SegmentStarted(_segment);
  }

  SessionEvent _finish() {
    _index = plan.segments.length - 1;
    _elapsed = _segment.duration;
    _finished = true;
    return const SessionFinished();
  }
}
