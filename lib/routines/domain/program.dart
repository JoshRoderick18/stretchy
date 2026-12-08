import 'equipment.dart';
import 'exercise.dart';
import 'routine.dart';

class Program {
  const Program({
    required this.id,
    required this.name,
    required this.summary,
    required this.tone,
    required this.careNote,
    required this.cover,
    required this.routines,
  });

  final String id;
  final String name;
  final String summary;
  final RoutineTone tone;
  final String careNote;
  final Exercise cover;
  final List<Routine> routines;

  Set<Equipment> get equipment => {for (final routine in routines) ...routine.equipment};

  Program availableWith(Set<Equipment> owned) {
    return Program(
      id: id,
      name: name,
      summary: summary,
      tone: tone,
      careNote: careNote,
      cover: cover,
      routines: List.unmodifiable([for (final routine in routines) routine.availableWith(owned)]),
    );
  }
}
