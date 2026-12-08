import '../../routines/domain/exercise.dart';
import 'segment.dart';

class SessionSnapshot {
  const SessionSnapshot({
    required this.segment,
    required this.segmentIndex,
    required this.elapsed,
    required this.isPaused,
    required this.isFinished,
    required this.exerciseCount,
    required this.nextExercise,
    required this.remainingTotal,
    required this.exerciseProgress,
  });

  final Segment segment;
  final int segmentIndex;
  final Duration elapsed;
  final bool isPaused;
  final bool isFinished;
  final int exerciseCount;
  final Exercise? nextExercise;
  final Duration remainingTotal;
  final double exerciseProgress;

  Duration get remaining => segment.duration - elapsed;

  int get secondsLeft {
    return (remaining.inMicroseconds / Duration.microsecondsPerSecond).ceil();
  }

  double get progress {
    if (segment.duration == Duration.zero) {
      return 1;
    }
    return elapsed.inMicroseconds / segment.duration.inMicroseconds;
  }

  int get exerciseNumber => segment.exerciseIndex + 1;
}
