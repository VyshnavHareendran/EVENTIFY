class RoleBrief {
  const RoleBrief({
    required this.title,
    required this.subtitle,
    required this.metrics,
  });

  final String title;
  final String subtitle;
  final List<String> metrics;

  factory RoleBrief.fromJson(Map<String, dynamic> json) {
    return RoleBrief(
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      metrics: (json['metrics'] as List<dynamic>? ?? []).cast<String>(),
    );
  }
}
