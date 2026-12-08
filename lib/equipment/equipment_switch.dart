import 'package:flutter/material.dart';

import '../design/app_text.dart';
import '../design/palette.dart';
import '../design/pressable.dart';
import '../routines/domain/equipment.dart';
import '../routines/domain/routine.dart';

extension EquipmentLabels on Equipment {
  String get ownedLabel {
    return switch (this) {
      Equipment.band => 'Con banda elástica',
    };
  }

  String get missingLabel {
    return switch (this) {
      Equipment.band => 'Sin banda elástica',
    };
  }
}

class EquipmentSwitch extends StatelessWidget {
  const EquipmentSwitch({
    super.key,
    required this.equipment,
    required this.owned,
    required this.tone,
    required this.onToggle,
  });

  final Equipment equipment;
  final bool owned;
  final RoutineTone tone;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = tone.colors;
    return Pressable(
      onPressed: onToggle,
      builder: (context, focused) {
        return FocusHalo(
          focused: focused,
          radius: 24,
          ringColor: colors.strong,
          glowColor: colors.strong,
          scale: 1.05,
          child: Container(
            height: 48,
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 0),
            decoration: BoxDecoration(
              color: Palette.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(color: Palette.shadow, blurRadius: 14, offset: Offset(0, 6)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  owned ? equipment.ownedLabel : equipment.missingLabel,
                  style: AppText.style(16, weight: 800, color: owned ? colors.deep : Palette.inkSoft),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 46,
                  height: 26,
                  padding: const EdgeInsets.all(3),
                  alignment: owned ? Alignment.centerRight : Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: owned ? colors.strong : Palette.outline,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(color: Palette.surface, shape: BoxShape.circle),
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
