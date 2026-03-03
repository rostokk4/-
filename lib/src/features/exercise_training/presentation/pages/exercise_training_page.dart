import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/quick_set_entry_provider.dart';

class ExerciseTrainingPage extends ConsumerStatefulWidget {
  const ExerciseTrainingPage({super.key, required this.exerciseId});

  final int exerciseId;

  @override
  ConsumerState<ExerciseTrainingPage> createState() => _ExerciseTrainingPageState();
}

class _ExerciseTrainingPageState extends ConsumerState<ExerciseTrainingPage> {
  final _customRepsController = TextEditingController();
  static const _quickReps = [8, 9, 10, 11, 12, 15];

  @override
  void dispose() {
    _customRepsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stateAsync = ref.watch(quickSetEntryControllerProvider(widget.exerciseId));

    return Scaffold(
      appBar: AppBar(title: const Text('Тренировка упражнения')),
      body: stateAsync.when(
        data: (state) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Следующий подход: #${state.nextSetNumber}'),
                      const SizedBox(height: 8),
                      Text(
                        'Вес автоподстановки: ${state.suggestedWeightKg.toStringAsFixed(1)} кг',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final reps in _quickReps)
                    FilledButton.tonal(
                      onPressed: () => _addSet(reps),
                      child: Text('$reps'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customRepsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Свои повторения'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      final reps = int.tryParse(_customRepsController.text.trim());
                      if (reps == null || reps <= 0) return;
                      _addSet(reps);
                      _customRepsController.clear();
                    },
                    child: const Text('Добавить'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _addSet(10),
                icon: const Icon(Icons.add),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('+1 подход (10 повторений)'),
                ),
              ),
              const SizedBox(height: 16),
              Text('Сохранённые подходы', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: state.savedSets.length,
                  itemBuilder: (context, index) {
                    final set = state.savedSets[index];
                    return ListTile(
                      leading: CircleAvatar(child: Text('${set.setNumber}')),
                      title: Text('${set.reps} повторений'),
                      subtitle: Text('${set.weightKg.toStringAsFixed(1)} кг'),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Ошибка: $error')),
      ),
    );
  }

  Future<void> _addSet(int reps) async {
    await ref
        .read(quickSetEntryControllerProvider(widget.exerciseId).notifier)
        .addQuickSet(reps: reps);
  }
}
