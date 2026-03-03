import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../../core/utils/isar_provider.dart';
import '../../../training/data/models/training_session_model.dart';
import '../../../training/data/models/workout_set_model.dart';

final quickSetEntryControllerProvider =
    AutoDisposeAsyncNotifierProviderFamily<QuickSetEntryController, QuickSetState, int>(
  QuickSetEntryController.new,
);

class QuickSetState {
  const QuickSetState({
    required this.exerciseId,
    required this.sessionId,
    required this.nextSetNumber,
    required this.suggestedWeightKg,
    required this.savedSets,
  });

  final int exerciseId;
  final int sessionId;
  final int nextSetNumber;
  final double suggestedWeightKg;
  final List<WorkoutSetModel> savedSets;
}

class QuickSetEntryController extends AutoDisposeFamilyAsyncNotifier<QuickSetState, int> {
  late final Isar _isar;

  @override
  Future<QuickSetState> build(int exerciseId) async {
    _isar = await ref.read(isarProvider.future);

    final activeSession = await _resolveSession(exerciseId);
    final sets = await _isar.workoutSets
        .filter()
        .trainingSessionIdEqualTo(activeSession.id)
        .sortBySetNumber()
        .findAll();

    final exercise = await _isar.exercises.get(exerciseId);
    final suggestedWeight = sets.isNotEmpty
        ? sets.last.weightKg
        : (exercise?.currentWeightKg ?? 0);

    return QuickSetState(
      exerciseId: exerciseId,
      sessionId: activeSession.id,
      nextSetNumber: sets.length + 1,
      suggestedWeightKg: suggestedWeight,
      savedSets: sets,
    );
  }

  Future<void> addQuickSet({required int reps}) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final newSet = WorkoutSetModel(
      exerciseId: current.exerciseId,
      trainingSessionId: current.sessionId,
      weightKg: current.suggestedWeightKg,
      reps: reps,
      setNumber: current.nextSetNumber,
    );

    await _isar.writeTxn(() async {
      await _isar.workoutSets.put(newSet);
    });

    final updatedSets = [...current.savedSets, newSet];
    state = AsyncData(
      QuickSetState(
        exerciseId: current.exerciseId,
        sessionId: current.sessionId,
        nextSetNumber: current.nextSetNumber + 1,
        suggestedWeightKg: newSet.weightKg,
        savedSets: updatedSets,
      ),
    );
  }

  Future<TrainingSessionModel> _resolveSession(int exerciseId) async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);

    final existing = await _isar.trainingSessions
        .filter()
        .exerciseIdEqualTo(exerciseId)
        .startedAtGreaterThan(startOfDay)
        .sortByStartedAtDesc()
        .findFirst();

    if (existing != null) return existing;

    final created = TrainingSessionModel(exerciseId: exerciseId, startedAt: DateTime.now());
    await _isar.writeTxn(() async => _isar.trainingSessions.put(created));
    return created;
  }
}
