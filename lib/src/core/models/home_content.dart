import 'package:eventify/src/core/models/dashboard_stat.dart';
import 'package:eventify/src/core/models/event_item.dart';
import 'package:eventify/src/core/models/role_brief.dart';

class HomeContent {
  const HomeContent({
    required this.metrics,
    required this.roles,
    required this.recommendationSignals,
    required this.featuredEvents,
  });

  final List<DashboardStat> metrics;
  final List<RoleBrief> roles;
  final List<String> recommendationSignals;
  final List<EventItem> featuredEvents;

  factory HomeContent.fromJson(Map<String, dynamic> json) {
    return HomeContent(
      metrics: (json['metrics'] as List<dynamic>? ?? [])
          .map((item) => DashboardStat.fromJson(item as Map<String, dynamic>))
          .toList(),
      roles: (json['roles'] as List<dynamic>? ?? [])
          .map((item) => RoleBrief.fromJson(item as Map<String, dynamic>))
          .toList(),
      recommendationSignals: (json['recommendation_signals'] as List<dynamic>? ?? []).cast<String>(),
      featuredEvents: (json['featured_events'] as List<dynamic>? ?? [])
          .map((item) => EventItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
