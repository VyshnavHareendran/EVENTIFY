class RegistrationRecord {
  const RegistrationRecord({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.name,
    required this.email,
    required this.participantType,
    required this.attendanceMarked,
    required this.issuedQrToken,
    required this.registeredAt,
    this.attendeeCode,
    this.attendedAt,
    this.verifiedBy,
  });

  final String id;
  final String eventId;
  final String userId;
  final String name;
  final String email;
  final String participantType;
  final String? attendeeCode;
  final bool attendanceMarked;
  final String issuedQrToken;
  final DateTime? registeredAt;
  final DateTime? attendedAt;
  final String? verifiedBy;

  bool get isOutsider => participantType == 'outsider';

  factory RegistrationRecord.fromJson(Map<String, dynamic> json) {
    return RegistrationRecord(
      id: json['id'] as String? ?? '',
      eventId: json['event_id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      participantType: json['participant_type'] as String? ?? 'student',
      attendeeCode: json['attendee_code'] as String?,
      attendanceMarked: json['attendance_marked'] as bool? ?? false,
      issuedQrToken: json['issued_qr_token'] as String? ?? '',
      registeredAt: DateTime.tryParse(json['registered_at'] as String? ?? ''),
      attendedAt: DateTime.tryParse(json['attended_at'] as String? ?? ''),
      verifiedBy: json['verified_by'] as String?,
    );
  }
}
