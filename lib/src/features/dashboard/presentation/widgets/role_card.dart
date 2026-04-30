import 'package:eventify/src/core/models/role_brief.dart';
import 'package:flutter/material.dart';

class RoleCard extends StatelessWidget {
  const RoleCard({super.key, required this.role});

  final RoleBrief role;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(role.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(role.subtitle, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 14),
            ...role.metrics.map(
              (metric) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle_outline, size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(metric)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
