import 'package:isar/isar.dart';

part 'workout_set_model.g.dart';

@Collection(accessor: 'workoutSets')
class WorkoutSetModel {
  WorkoutSetModel({
    this.id = Isar.autoIncrement,
    required this.exerciseId,
    required this.trainingSessionId,
    required this.weightKg,
    required this.reps,
    required this.setNumber,
    DateTime? completedAt,
  }) : completedAt = completedAt ?? DateTime.now();

  Id id;

  @Index()
  late Id exerciseId;

  @Index()
  late Id trainingSessionId;

  late double weightKg;
  late int reps;
  late int setNumber;
  late DateTime completedAt;
}
