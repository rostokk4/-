import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/isar_provider.dart';
import '../../domain/entities/exercise_readiness_vm.dart';
import '../../domain/services/progression_status_service.dart';

final progressionStatusServiceProvider = Provider((ref) => const ProgressionStatusService());

final todayExerciseReadinessProvider = FutureProvider<List<ExerciseReadinessVm>>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  final service = ref.watch(progressionStatusServiceProvider);

  final exercises = await isar.exercises.filter().isScheduledTodayEqualTo(true).findAll();
  final readiness = <ExerciseReadinessVm>[];

  for (final exercise in exercises) {
    final rule = await isar.progressionRules.get(exercise.progressionRuleId);
    if (rule == null) continue;

    final sets = await isar.workoutSets
        .filter()
        .exerciseIdEqualTo(exercise.id)
        .weightKgEqualTo(exercise.currentWeightKg)
        .findAll();

    final sessions = await isar.trainingSessions.filter().exerciseIdEqualTo(exercise.id).findAll();

    final result = service.evaluate(rule: rule, setsAtCurrentWeight: sets, sessions: sessions);
    readiness.add(ExerciseReadinessVm(exercise: exercise, rule: rule, result: result));
  }

  readiness.sort((a, b) => a.result.remainingReps.compareTo(b.result.remainingReps));
  return readiness;
});
