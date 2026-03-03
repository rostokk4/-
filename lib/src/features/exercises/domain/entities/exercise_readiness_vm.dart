import '../../data/models/exercise_model.dart';
import '../../data/models/progression_rule_model.dart';
import '../services/progression_status_service.dart';

class ExerciseReadinessVm {
  const ExerciseReadinessVm({
    required this.exercise,
    required this.rule,
    required this.result,
  });

  final ExerciseModel exercise;
  final ProgressionRuleModel rule;
  final ProgressStatusResult result;
}
