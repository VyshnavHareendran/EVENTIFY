class DashboardStat {
  const DashboardStat({
    required this.label,
    required this.value,
    required this.caption,
  });

  final String label;
  final String value;
  final String caption;

  factory DashboardStat.fromJson(Map<String, dynamic> json) {
    return DashboardStat(
      label: json['label'] as String? ?? '',
      value: json['value'] as String? ?? '',
      caption: json['caption'] as String? ?? json['change'] as String? ?? '',
    );
  }
}
