import 'package:eventify/src/core/models/event_item.dart';
import 'package:eventify/src/core/widgets/event_hero_banner.dart';
import 'package:flutter/material.dart';

class EventCard extends StatelessWidget {
  const EventCard(
    this.event, {
    super.key,
    this.onTap,
  });

  final EventItem event;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 220,
                width: double.infinity,
                child: EventHeroBanner(
                  event: event,
                  showCategoryPill: false,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(event.category.toUpperCase(), style: theme.textTheme.bodyMedium),
                              const SizedBox(height: 8),
                              Text(event.title, style: theme.textTheme.titleLarge),
                              const SizedBox(height: 8),
                              Text('${event.dateLabel}  •  ${event.venue}', style: theme.textTheme.bodyLarge),
                            ],
                          ),
                        ),
                        if (event.isRecommended)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.secondary.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text('Recommended'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(event.summary, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: event.tags.map((tag) => Chip(label: Text(tag))).toList(),
                    ),
                    const SizedBox(height: 14),
                    LinearProgressIndicator(
                      value: event.fillRate.clamp(0.0, 1.0).toDouble(),
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(999),
                      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.08),
                    ),
                    const SizedBox(height: 8),
                    Text('${event.registered}/${event.capacity} seats filled'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
