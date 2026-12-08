import '../../session/domain/session_plan.dart';
import '../domain/program.dart';
import '../domain/routine.dart';

extension RoutineFacts on Routine {
  Duration get totalDuration => SessionPlan.fromRoutine(this).totalDuration;

  String get durationLabel => '${(totalDuration.inSeconds / 60).round()} min';

  String get exerciseCountLabel => '${steps.length} ejercicios';
}

extension ProgramFacts on Program {
  String get routineCountLabel => '${routines.length} rutinas';

  String get durationRangeLabel {
    final minutes = [for (final routine in routines) (routine.totalDuration.inSeconds / 60).round()]
      ..sort();
    return minutes.first == minutes.last
        ? '${minutes.first} min'
        : '${minutes.first} a ${minutes.last} min';
  }
}

extension RoutineStepFacts on RoutineStep {
  String get durationLabel {
    final seconds = '${work.inSeconds} s';
    return exercise.sided ? '$seconds por lado' : seconds;
  }
}
