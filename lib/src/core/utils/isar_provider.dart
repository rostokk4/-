import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/exercises/data/models/exercise_model.dart';
import '../../features/exercises/data/models/progression_rule_model.dart';
import '../../features/training/data/models/training_session_model.dart';
import '../../features/training/data/models/workout_set_model.dart';

final isarProvider = FutureProvider<Isar>((ref) async {
  final dir = await getApplicationDocumentsDirectory();
  return Isar.open(
    [
      ExerciseModelSchema,
      ProgressionRuleModelSchema,
      WorkoutSetModelSchema,
      TrainingSessionModelSchema,
    ],
    directory: dir.path,
    inspector: true,
  );
});
