import 'package:flutter/material.dart';

import '../design/app_text.dart';
import '../design/controls.dart';
import '../design/palette.dart';
import '../design/soft_background.dart';
import '../equipment/equipment_scope.dart';
import '../program/program_screen.dart';
import '../routines/domain/program.dart';
import '../routines/presentation/cover_card.dart';
import '../routines/presentation/routine_facts.dart';
import 'spanish_date.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.programs, required this.today});

  final List<Program> programs;
  final DateTime Function() today;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const SoftBackground(),
        Padding(
          padding: const EdgeInsets.fromLTRB(48, 30, 48, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BrandBar(
                trailing: Text(
                  longSpanishDate(today()),
                  style: AppText.style(17, weight: 700, color: Palette.inkSoft),
                ),
              ),
              const SizedBox(height: 16),
              Text('¿Qué trabajamos hoy?', style: AppText.style(34, weight: 900)),
              const SizedBox(height: 2),
              Text(
                'Elige un programa y después tu rutina.',
                style: AppText.style(18, weight: 600, color: Palette.inkSoft),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (index, program) in programs.indexed) ...[
                    if (index > 0) const SizedBox(width: 28),
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 404),
                        child: _ProgramCard(program: program, autofocus: index == 0),
                      ),
                    ),
                  ],
                ],
              ),
              const Spacer(),
              const Center(
                child: KeyHints(
                  hints: [
                    KeyHint.icons([
                      Icons.chevron_left_rounded,
                      Icons.chevron_right_rounded,
                    ], 'Elegir'),
                    KeyHint('OK', 'Abrir'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({required this.program, required this.autofocus});

  final Program program;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final available = program.availableWith(EquipmentScope.of(context).owned);
    return CoverCard(
      cover: program.cover,
      tone: program.tone,
      title: program.name,
      summary: program.summary,
      facts: [
        CardFact(available.routineCountLabel, icon: Icons.playlist_play_rounded),
        CardFact(available.durationRangeLabel, icon: Icons.schedule_rounded),
      ],
      autofocus: autofocus,
      height: 300,
      coverHeight: 150,
      titleSize: 28,
      onPressed: () {
        Navigator.of(
          context,
        ).push(SoftPageRoute<void>(builder: (context) => ProgramScreen(program: program)));
      },
    );
  }
}
