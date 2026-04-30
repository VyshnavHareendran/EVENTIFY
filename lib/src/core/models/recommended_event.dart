import 'package:eventify/src/core/models/event_item.dart';

class RecommendedEvent {
  const RecommendedEvent({
    required this.event,
    required this.score,
    required this.reasons,
  });

  final EventItem event;
  final double score;
  final List<String> reasons;

  factory RecommendedEvent.fromJson(Map<String, dynamic> json) {
    return RecommendedEvent(
      event: EventItem.fromJson(json['event'] as Map<String, dynamic>),
      score: (json['score'] as num?)?.toDouble() ?? 0,
      reasons: (json['reasons'] as List<dynamic>? ?? []).map((item) => item.toString()).toList(),
    );
  }
}
