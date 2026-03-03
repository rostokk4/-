import 'package:flutter/material.dart';

import '../../../exercises/domain/services/progression_status_service.dart';

class ReadinessBadge extends StatelessWidget {
  const ReadinessBadge({super.key, required this.status});

  final ProgressReadinessStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      ProgressReadinessStatus.ready => (Colors.greenAccent, 'Можно повышать'),
      ProgressReadinessStatus.almost => (Colors.amberAccent, 'Почти готово'),
      ProgressReadinessStatus.notReady => (Colors.redAccent, 'Ещё рано'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
    );
  }
}
