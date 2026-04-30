import 'package:eventify/src/core/models/dashboard_stat.dart';
import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.stat});

  final DashboardStat stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(stat.label, style: theme.textTheme.bodyMedium),
            const Spacer(),
            Text(stat.value, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(stat.caption, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
