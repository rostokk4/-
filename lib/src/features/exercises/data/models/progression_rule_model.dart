import 'package:isar/isar.dart';

part 'progression_rule_model.g.dart';

/// Тип алгоритма прогрессии для конкретного упражнения.
enum ProgressionRuleType {
  classic4x10,
  strength5x5,
  hypertrophy3x12,
  autoLastSet10x3,
}

@Collection(accessor: 'progressionRules')
class ProgressionRuleModel {
  ProgressionRuleModel({
    this.id = Isar.autoIncrement,
    required this.name,
    required this.type,
    this.targetReps = 0,
    this.requiredSuccessfulWorkouts = 0,
    this.lastSetRepThreshold = 0,
    this.setCountHint = 0,
    this.repsPerSetHint = 0,
  });

  Id id;

  /// Отображаемое имя правила (например, "Классика 4x10").
  @Index(caseSensitive: false)
  late String name;

  @Enumerated(EnumType.name)
  late ProgressionRuleType type;

  /// Цель в повторениях для кумулятивных схем (4x10, 5x5, 3x12).
  late int targetReps;

  /// Для авторежима: количество успешных тренировок подряд.
  late int requiredSuccessfulWorkouts;

  /// Для авторежима: сколько повторений должно быть в последнем подходе.
  late int lastSetRepThreshold;

  /// Декоративная подсказка по количеству подходов в шаблоне.
  late int setCountHint;

  /// Декоративная подсказка по повторениям в подходе.
  late int repsPerSetHint;
}
