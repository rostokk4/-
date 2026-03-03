import 'package:collection/collection.dart';

import '../../data/models/progression_rule_model.dart';
import '../../../training/data/models/training_session_model.dart';
import '../../../training/data/models/workout_set_model.dart';

enum ProgressReadinessStatus { ready, almost, notReady }

class ProgressStatusResult {
  const ProgressStatusResult({
    required this.status,
    required this.remainingReps,
    required this.successStreak,
    required this.description,
  });

  final ProgressReadinessStatus status;
  final int remainingReps;
  final int successStreak;
  final String description;
}

/// Чистый domain-сервис: вычисляет готовность к повышению веса.
class ProgressionStatusService {
  const ProgressionStatusService();

  ProgressStatusResult evaluate({
    required ProgressionRuleModel rule,
    required List<WorkoutSetModel> setsAtCurrentWeight,
    required List<TrainingSessionModel> sessions,
  }) {
    if (rule.type == ProgressionRuleType.autoLastSet10x3) {
      return _evaluateAutoRule(rule: rule, sets: setsAtCurrentWeight, sessions: sessions);
    }

    final completedReps = setsAtCurrentWeight.fold<int>(0, (sum, set) => sum + set.reps);
    final remaining = (rule.targetReps - completedReps).clamp(0, 99999);

    if (remaining == 0) {
      return const ProgressStatusResult(
        status: ProgressReadinessStatus.ready,
        remainingReps: 0,
        successStreak: 0,
        description: 'Цель достигнута: вес можно повышать.',
      );
    }

    if (remaining <= 8) {
      return ProgressStatusResult(
        status: ProgressReadinessStatus.almost,
        remainingReps: remaining,
        successStreak: 0,
        description: 'Осталось $remaining повторений до повышения веса.',
      );
    }

    return ProgressStatusResult(
      status: ProgressReadinessStatus.notReady,
      remainingReps: remaining,
      successStreak: 0,
      description: 'Ещё рано: осталось $remaining повторений.',
    );
  }

  ProgressStatusResult _evaluateAutoRule({
    required ProgressionRuleModel rule,
    required List<WorkoutSetModel> sets,
    required List<TrainingSessionModel> sessions,
  }) {
    final sessionsById = {for (final session in sessions) session.id: session};

    final groupedBySession = groupBy<WorkoutSetModel, int>(
      sets,
      (set) => set.trainingSessionId,
    );

    final sortedSessionIds = groupedBySession.keys.toList()
      ..sort((a, b) {
        final left = sessionsById[a]?.startedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = sessionsById[b]?.startedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return right.compareTo(left);
      });

    var streak = 0;
    for (final sessionId in sortedSessionIds) {
      final sessionSets = groupedBySession[sessionId]!..sort((a, b) => a.setNumber.compareTo(b.setNumber));
      final lastSet = sessionSets?.lastOrNull;

      final isSuccessful = lastSet != null && lastSet.reps >= rule.lastSetRepThreshold;
      if (!isSuccessful) break;
      streak += 1;
    }

    final remainingWorkouts = (rule.requiredSuccessfulWorkouts - streak).clamp(0, 999);
    if (remainingWorkouts == 0) {
      return ProgressStatusResult(
        status: ProgressReadinessStatus.ready,
        remainingReps: 0,
        successStreak: streak,
        description: 'Есть $streak успешные тренировки подряд. Вес можно повышать.',
      );
    }

    if (remainingWorkouts == 1) {
      return ProgressStatusResult(
        status: ProgressReadinessStatus.almost,
        remainingReps: 0,
        successStreak: streak,
        description: 'Нужна ещё 1 успешная тренировка в последнем подходе.',
      );
    }

    return ProgressStatusResult(
      status: ProgressReadinessStatus.notReady,
      remainingReps: 0,
      successStreak: streak,
      description: 'Нужно ещё $remainingWorkouts успешные тренировки подряд.',
    );
  }
}
