import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/exercise_training/presentation/pages/exercise_training_page.dart';
import '../../features/today/presentation/pages/today_in_gym_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/today',
    routes: [
      GoRoute(
        path: '/today',
        builder: (_, __) => const TodayInGymPage(),
      ),
      GoRoute(
        path: '/gym',
        builder: (_, __) => const _PlaceholderPage(title: 'Мой зал'),
      ),
      GoRoute(
        path: '/exercise/:id/train',
        builder: (_, state) {
          final exerciseId = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return ExerciseTrainingPage(exerciseId: exerciseId);
        },
      ),
      GoRoute(
        path: '/exercise/:id/details',
        builder: (_, __) => const _PlaceholderPage(title: 'Детали упражнения'),
      ),
      GoRoute(
        path: '/exercise/:id/settings',
        builder: (_, __) => const _PlaceholderPage(title: 'Настройки упражнения'),
      ),
    ],
  );
});

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title (MVP scaffold)',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
