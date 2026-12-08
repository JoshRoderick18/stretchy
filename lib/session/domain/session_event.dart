import 'segment.dart';

sealed class SessionEvent {
  const SessionEvent();
}

class SegmentStarted extends SessionEvent {
  const SegmentStarted(this.segment);

  final Segment segment;
}

class SecondsLeft extends SessionEvent {
  const SecondsLeft(this.segment, this.seconds);

  final Segment segment;
  final int seconds;
}

class SessionFinished extends SessionEvent {
  const SessionFinished();
}
