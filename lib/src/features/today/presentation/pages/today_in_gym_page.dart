import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../exercises/presentation/providers/exercise_readiness_provider.dart';
import '../widgets/readiness_badge.dart';

class TodayInGymPage extends ConsumerWidget {
  const TodayInGymPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readinessAsync = ref.watch(todayExerciseReadinessProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Сегодня в зале')),
      body: readinessAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('На сегодня упражнения не запланированы.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];

              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(item.exercise.name),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(item.result.description),
                  ),
                  trailing: ReadinessBadge(status: item.result.status),
                  onTap: () => context.push('/exercise/${item.exercise.id}/train'),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Ошибка: $error')),
      ),
    );
  }
}
