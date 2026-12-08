import 'package:flutter/material.dart';

import '../design/app_text.dart';
import '../design/controls.dart';
import '../design/palette.dart';
import '../design/soft_background.dart';
import '../equipment/equipment_scope.dart';
import '../equipment/equipment_switch.dart';
import '../routine_detail/routine_detail_screen.dart';
import '../routines/domain/program.dart';
import '../routines/domain/routine.dart';
import '../routines/presentation/cover_card.dart';
import '../routines/presentation/routine_facts.dart';

class ProgramScreen extends StatelessWidget {
  const ProgramScreen({super.key, required this.program});

  final Program program;

  @override
  Widget build(BuildContext context) {
    final tone = program.tone.colors;
    final equipment = EquipmentScope.of(context);
    final switches = program.equipment;
    final routines = program.availableWith(equipment.owned).routines;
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
                trailing: Tag(
                  label: 'PROGRAMA',
                  background: tone.light,
                  foreground: tone.deep,
                  size: 12,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(program.name, style: AppText.style(34, weight: 900)),
                        const SizedBox(height: 2),
                        Text(
                          'Elige una rutina y sigue la guía paso a paso.',
                          style: AppText.style(18, weight: 600, color: Palette.inkSoft),
                        ),
                      ],
                    ),
                  ),
                  for (final item in switches)
                    EquipmentSwitch(
                      equipment: item,
                      owned: equipment.owns(item),
                      tone: program.tone,
                      onToggle: () => equipment.toggle(item),
                    ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  for (final (index, routine) in routines.indexed) ...[
                    if (index > 0) const SizedBox(width: 24),
                    Expanded(
                      child: _RoutineCard(
                        routine: routine,
                        careNote: program.careNote,
                        autofocus: index == 0,
                      ),
                    ),
                  ],
                ],
              ),
              const Spacer(),
              Center(
                child: KeyHints(
                  hints: [
                    const KeyHint.icons([
                      Icons.chevron_left_rounded,
                      Icons.chevron_right_rounded,
                    ], 'Elegir'),
                    const KeyHint('OK', 'Abrir'),
                    if (switches.isNotEmpty)
                      const KeyHint.icons([Icons.keyboard_arrow_up_rounded], 'Equipo'),
                    const KeyHint.icons([Icons.arrow_back_rounded], 'Programas'),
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

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({required this.routine, required this.careNote, required this.autofocus});

  final Routine routine;
  final String careNote;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return CoverCard(
      cover: routine.cover,
      tone: routine.tone,
      title: routine.name,
      summary: routine.summary,
      facts: [
        CardFact(routine.durationLabel, icon: Icons.schedule_rounded),
        CardFact(routine.exerciseCountLabel),
      ],
      autofocus: autofocus,
      onPressed: () {
        Navigator.of(context).push(
          SoftPageRoute<void>(
            builder: (context) => RoutineDetailScreen(routine: routine, careNote: careNote),
          ),
        );
      },
    );
  }
}
