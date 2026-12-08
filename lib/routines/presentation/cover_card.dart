import 'package:flutter/material.dart';

import '../../design/app_text.dart';
import '../../design/controls.dart';
import '../../design/palette.dart';
import '../../design/pressable.dart';
import '../domain/exercise.dart';
import '../domain/routine.dart';
import 'exercise_thumb.dart';

class CardFact {
  const CardFact(this.label, {this.icon});

  final String label;
  final IconData? icon;
}

class CoverCard extends StatelessWidget {
  const CoverCard({
    super.key,
    required this.cover,
    required this.tone,
    required this.title,
    required this.summary,
    required this.facts,
    required this.onPressed,
    this.autofocus = false,
    this.height = 282,
    this.coverHeight = 140,
    this.titleSize = 25,
  });

  final Exercise cover;
  final RoutineTone tone;
  final String title;
  final String summary;
  final List<CardFact> facts;
  final VoidCallback onPressed;
  final bool autofocus;
  final double height;
  final double coverHeight;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    final colors = tone.colors;
    return Pressable(
      autofocus: autofocus,
      onPressed: onPressed,
      builder: (context, focused) {
        return FocusHalo(
          focused: focused,
          radius: 30,
          ringColor: colors.strong,
          glowColor: colors.strong,
          scale: 1.06,
          child: Container(
            height: height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Palette.surface,
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(color: Palette.shadow, blurRadius: 22, offset: Offset(0, 10)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: coverHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ExerciseThumb(exercise: cover),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              colors.strong.withValues(alpha: 0),
                              colors.strong.withValues(alpha: 0.22),
                            ],
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(height: 6, color: colors.strong),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppText.style(titleSize, weight: 900)),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Text(
                            summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.style(
                              14.5,
                              weight: 600,
                              color: Palette.inkSoft,
                              height: 1.25,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            for (final (index, fact) in facts.indexed) ...[
                              if (index > 0) const SizedBox(width: 8),
                              Tag(
                                label: fact.label,
                                icon: fact.icon,
                                background: colors.light,
                                foreground: colors.deep,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
