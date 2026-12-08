import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/app_text.dart';
import '../design/controls.dart';
import '../design/palette.dart';
import '../design/soft_background.dart';
import '../routines/domain/routine.dart';
import '../routines/presentation/exercise_thumb.dart';
import '../routines/presentation/routine_facts.dart';
import '../session/presentation/session_screen.dart';

class RoutineDetailScreen extends StatelessWidget {
  const RoutineDetailScreen({super.key, required this.routine, required this.careNote});

  final Routine routine;
  final String careNote;

  @override
  Widget build(BuildContext context) {
    final tone = routine.tone.colors;
    return Stack(
      fit: StackFit.expand,
      children: [
        const SoftBackground(),
        Padding(
          padding: const EdgeInsets.fromLTRB(48, 36, 48, 30),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 372,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Tag(
                      label: 'RUTINA',
                      background: tone.light,
                      foreground: tone.deep,
                      size: 12,
                    ),
                    const SizedBox(height: 10),
                    Text(routine.name, style: AppText.style(42, weight: 900, height: 1.05)),
                    const SizedBox(height: 10),
                    Text(
                      routine.summary,
                      style: AppText.style(17, weight: 600, color: Palette.inkSoft, height: 1.3),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Tag(
                          label: routine.durationLabel,
                          icon: Icons.schedule_rounded,
                          background: Palette.surface,
                          foreground: tone.deep,
                          size: 15,
                        ),
                        const SizedBox(width: 10),
                        Tag(
                          label: routine.exerciseCountLabel,
                          icon: Icons.self_improvement_rounded,
                          background: Palette.surface,
                          foreground: tone.deep,
                          size: 15,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _CareNote(text: careNote),
                    const Spacer(),
                    Row(
                      children: [
                        PillButton(
                          label: 'Empezar',
                          icon: Icons.play_arrow_rounded,
                          color: tone.strong,
                          deepColor: tone.deep,
                          autofocus: true,
                          height: 62,
                          width: 204,
                          onPressed: () {
                            Navigator.of(context).push(
                              SoftPageRoute<void>(
                                builder: (context) => SessionScreen(routine: routine),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 16),
                        PillButton(
                          label: 'Volver',
                          filled: false,
                          height: 62,
                          width: 140,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 36),
              Expanded(child: _ExerciseList(routine: routine)),
            ],
          ),
        ),
      ],
    );
  }
}

class _CareNote extends StatelessWidget {
  const _CareNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
      decoration: BoxDecoration(
        color: Palette.surface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.favorite_rounded, color: Palette.rest, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppText.style(13.5, weight: 600, color: Palette.inkSoft, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseList extends StatelessWidget {
  const _ExerciseList({required this.routine});

  final Routine routine;

  @override
  Widget build(BuildContext context) {
    final tone = routine.tone.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Palette.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(color: Palette.shadow, blurRadius: 22, offset: Offset(0, 10)),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final rowHeight = math.min(62.0, constraints.maxHeight / routine.steps.length);
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (index, step) in routine.steps.indexed)
                SizedBox(
                  height: rowHeight,
                  child: _ExerciseRow(
                    number: index + 1,
                    step: step,
                    tone: tone,
                    rowHeight: rowHeight,
                    divided: index > 0,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({
    required this.number,
    required this.step,
    required this.tone,
    required this.rowHeight,
    required this.divided,
  });

  final int number;
  final RoutineStep step;
  final ToneColors tone;
  final double rowHeight;
  final bool divided;

  @override
  Widget build(BuildContext context) {
    final thumbHeight = rowHeight - 10;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divided ? const Border(top: BorderSide(color: Palette.outline)) : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '$number',
              textAlign: TextAlign.center,
              style: AppText.style(16, weight: 900, color: tone.deep),
            ),
          ),
          const SizedBox(width: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: thumbHeight * 16 / 9,
              height: thumbHeight,
              child: ExerciseThumb(exercise: step.exercise),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              step.exercise.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.style(17, weight: 800),
            ),
          ),
          Text(
            step.durationLabel,
            style: AppText.style(14.5, weight: 700, color: Palette.inkSoft),
          ),
          const SizedBox(width: 6),
        ],
      ),
    );
  }
}
