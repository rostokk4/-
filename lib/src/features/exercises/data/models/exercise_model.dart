import 'package:isar/isar.dart';

part 'exercise_model.g.dart';

@Collection(accessor: 'exercises')
class ExerciseModel {
  ExerciseModel({
    this.id = Isar.autoIncrement,
    required this.name,
    required this.currentWeightKg,
    required this.progressionRuleId,
    this.isScheduledToday = true,
    this.sortOrder = 0,
    this.createdAt,
    this.updatedAt,
  }) {
    final now = DateTime.now();
    createdAt ??= now;
    updatedAt ??= now;
  }

  Id id;

  @Index(caseSensitive: false)
  late String name;

  /// Текущий рабочий вес упражнения.
  late double currentWeightKg;

  /// FK на отдельную коллекцию правил.
  @Index()
  late Id progressionRuleId;

  /// Флаг участия в сегодняшней тренировке.
  @Index()
  late bool isScheduledToday;

  /// Локальный порядок для списка "Мой зал".
  late int sortOrder;

  DateTime? createdAt;
  DateTime? updatedAt;
}
