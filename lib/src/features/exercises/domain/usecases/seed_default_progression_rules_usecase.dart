import 'package:isar/isar.dart';

import '../../data/models/progression_rule_model.dart';

class SeedDefaultProgressionRulesUseCase {
  const SeedDefaultProgressionRulesUseCase();

  Future<void> call(Isar isar) async {
    final count = await isar.progressionRules.count();
    if (count > 0) return;

    final defaults = [
      ProgressionRuleModel(
        name: 'Классика 4×10',
        type: ProgressionRuleType.classic4x10,
        targetReps: 40,
        setCountHint: 4,
        repsPerSetHint: 10,
      ),
      ProgressionRuleModel(
        name: 'Силовой 5×5',
        type: ProgressionRuleType.strength5x5,
        targetReps: 25,
        setCountHint: 5,
        repsPerSetHint: 5,
      ),
      ProgressionRuleModel(
        name: 'Гипертрофия 3×12',
        type: ProgressionRuleType.hypertrophy3x12,
        targetReps: 36,
        setCountHint: 3,
        repsPerSetHint: 12,
      ),
      ProgressionRuleModel(
        name: 'Авто-режим',
        type: ProgressionRuleType.autoLastSet10x3,
        requiredSuccessfulWorkouts: 3,
        lastSetRepThreshold: 10,
        setCountHint: 3,
        repsPerSetHint: 10,
      ),
    ];

    await isar.writeTxn(() => isar.progressionRules.putAll(defaults));
  }
}
