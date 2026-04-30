import 'package:intl/intl.dart';

class EventItem {
  const EventItem({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.description,
    required this.venue,
    required this.dateLabel,
    required this.startsAt,
    required this.capacity,
    required this.registered,
    required this.tags,
    required this.isRecommended,
    required this.isCompleted,
    required this.gradientColors,
  });

  final String id;
  final String title;
  final String category;
  final String summary;
  final String description;
  final String venue;
  final String dateLabel;
  final DateTime? startsAt;
  final int capacity;
  final int registered;
  final List<String> tags;
  final bool isRecommended;
  final bool isCompleted;
  final List<int> gradientColors;

  double get fillRate => registered / capacity;

  factory EventItem.fromJson(Map<String, dynamic> json) {
    final startsAt = DateTime.tryParse(json['starts_at'] as String? ?? '');
    final dateLabel = startsAt == null ? '' : DateFormat('MMM d - h:mm a').format(startsAt.toLocal());

    return EventItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      description: json['description'] as String? ?? '',
      venue: json['venue'] as String? ?? '',
      dateLabel: dateLabel,
      startsAt: startsAt,
      capacity: json['capacity'] as int? ?? 0,
      registered: json['registered_count'] as int? ?? 0,
      tags: (json['tags'] as List<dynamic>? ?? []).cast<String>(),
      isRecommended: (json['recommended_score'] as num? ?? 0) >= 0.85,
      isCompleted: json['is_completed'] as bool? ?? false,
      gradientColors: (json['gradient_colors'] as List<dynamic>? ?? []).cast<int>(),
    );
  }
}
