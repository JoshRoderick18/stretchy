import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../design/app_text.dart';
import '../../design/controls.dart';
import '../../design/palette.dart';
import '../../routines/domain/exercise.dart';
import '../../routines/domain/routine.dart';
import '../../routines/presentation/exercise_thumb.dart';
import '../domain/segment.dart';
import '../domain/session_snapshot.dart';
import 'routine_progress_bar.dart';
import 'segment_look.dart';
import 'session_scope.dart';
import 'timer_ring.dart';

class SessionView extends StatelessWidget {
  const SessionView({
    super.key,
    required this.routine,
    required this.snapshot,
    required this.segmentProgress,
    required this.exerciseProgress,
  });

  final Routine routine;
  final SessionSnapshot snapshot;
  final ValueListenable<double> segmentProgress;
  final ValueListenable<double> exerciseProgress;

  static const _videoWidth = 562.0;
  static const _columnGap = 28.0;

  @override
  Widget build(BuildContext context) {
    final tone = routine.tone.colors;
    final segment = snapshot.segment;
    final look = SegmentLook.of(segment.kind);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 18),
      child: Column(
        children: [
          SizedBox(
            height: 30,
            child: _TopBar(
              routine: routine,
              snapshot: snapshot,
              exerciseProgress: exerciseProgress,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 320,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: _videoWidth,
                  child: _VideoCard(snapshot: snapshot, look: look),
                ),
                const SizedBox(width: _columnGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        headingOf(snapshot),
                        style: AppText.style(
                          13.5,
                          weight: 800,
                          color: tone.deep,
                          letterSpacing: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        segment.exercise.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.style(31, weight: 900, height: 1.08),
                      ),
                      Expanded(
                        child: Center(
                          child: TimerRing(
                            progress: segmentProgress,
                            secondsLeft: snapshot.secondsLeft,
                            caption: look.caption,
                            color: look.color,
                            deepColor: look.deepColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 84,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: _videoWidth,
                  child: _CuesCard(cues: segment.exercise.cues, color: tone.strong),
                ),
                const SizedBox(width: _columnGap),
                Expanded(
                  child: _NextCard(next: snapshot.nextExercise, tone: tone),
                ),
              ],
            ),
          ),
          const Spacer(),
          const KeyHints(
            hints: [
              KeyHint('OK', 'Pausa'),
              KeyHint.icons([Icons.chevron_left_rounded], 'Anterior'),
              KeyHint.icons([Icons.chevron_right_rounded], 'Siguiente'),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.routine,
    required this.snapshot,
    required this.exerciseProgress,
  });

  final Routine routine;
  final SessionSnapshot snapshot;
  final ValueListenable<double> exerciseProgress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const LogoMark(size: 26),
        const SizedBox(width: 10),
        Text(routine.name, style: AppText.style(16.5, weight: 800)),
        const SizedBox(width: 22),
        Expanded(
          child: RoutineProgressBar(
            exerciseCount: snapshot.exerciseCount,
            currentIndex: snapshot.segment.exerciseIndex,
            currentProgress: exerciseProgress,
            color: routine.tone.colors.strong,
          ),
        ),
        const SizedBox(width: 22),
        const Icon(Icons.schedule_rounded, color: Palette.inkSoft, size: 19),
        const SizedBox(width: 5),
        SizedBox(
          width: 50,
          child: Text(
            clockText(snapshot.remainingTotal),
            style: AppText.style(16.5, weight: 800),
          ),
        ),
      ],
    );
  }
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.snapshot, required this.look});

  final SessionSnapshot snapshot;
  final SegmentLook look;

  @override
  Widget build(BuildContext context) {
    final segment = snapshot.segment;
    final sideLabel = sideLabelOf(segment);
    final countingDown = segment.isLeadIn && snapshot.secondsLeft <= 3;
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(color: Palette.shadow, blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Palette.outline),
            SessionScope.of(context).videoBuilder(
              segment.exercise,
              mirrored: segment.side == ExerciseSide.second,
              playing: !snapshot.isPaused,
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Tag(
                label: look.status,
                icon: look.icon,
                background: look.color,
                foreground: Palette.surface,
                size: 16,
              ),
            ),
            if (sideLabel != null)
              Positioned(
                right: 12,
                top: 12,
                child: Tag(label: sideLabel, size: 16),
              ),
            if (countingDown)
              Center(
                child: _LeadInCountdown(
                  key: const Key('lead-in-countdown'),
                  seconds: snapshot.secondsLeft,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LeadInCountdown extends StatelessWidget {
  const _LeadInCountdown({super.key, required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(seconds),
      tween: Tween(begin: 1.4, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: Container(
        width: 156,
        height: 156,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Palette.surface.withValues(alpha: 0.94),
          shape: BoxShape.circle,
          border: Border.all(color: Palette.rest, width: 9),
          boxShadow: const [
            BoxShadow(color: Color(0x55102A40), blurRadius: 30, offset: Offset(0, 10)),
          ],
        ),
        child: Text(
          '$seconds',
          style: AppText.style(98, weight: 900, color: Palette.restDeep, height: 1),
        ),
      ),
    );
  }
}

class _CuesCard extends StatelessWidget {
  const _CuesCard({required this.cues, required this.color});

  final List<String> cues;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Palette.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final cue in cues)
            Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    cue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.style(17, weight: 700, height: 1.15),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _NextCard extends StatelessWidget {
  const _NextCard({required this.next, required this.tone});

  final Exercise? next;
  final ToneColors tone;

  @override
  Widget build(BuildContext context) {
    final upcoming = next;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Palette.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              width: 112,
              height: 64,
              child: upcoming == null
                  ? ColoredBox(
                      color: tone.light,
                      child: Icon(Icons.flag_rounded, color: tone.deep, size: 34),
                    )
                  : ExerciseThumb(exercise: upcoming),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DESPUÉS',
                  style: AppText.style(
                    11.5,
                    weight: 800,
                    color: Palette.inkSoft,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  upcoming?.name ?? 'Fin de la rutina',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.style(15.5, weight: 800, height: 1.15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
