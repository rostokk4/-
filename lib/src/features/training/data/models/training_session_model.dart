import 'package:isar/isar.dart';

part 'training_session_model.g.dart';

@Collection(accessor: 'trainingSessions')
class TrainingSessionModel {
  TrainingSessionModel({
    this.id = Isar.autoIncrement,
    required this.exerciseId,
    required this.startedAt,
    this.finishedAt,
    this.wasAutoProgressSuccess = false,
  });

  Id id;

  @Index()
  late Id exerciseId;

  late DateTime startedAt;
  DateTime? finishedAt;

  /// Для auto-режима фиксируем успех тренировки, чтобы считать streak.
  @Index()
  late bool wasAutoProgressSuccess;
}
