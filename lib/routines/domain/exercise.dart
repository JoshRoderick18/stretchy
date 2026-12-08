import 'equipment.dart';

class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.sided,
    required this.cues,
    required this.voiceHint,
    this.equipment,
  });

  final String id;
  final String name;
  final bool sided;
  final List<String> cues;
  final String voiceHint;
  final Equipment? equipment;
}
