enum UserRole {
  student,
  outsider,
  staff,
  admin,
}

extension UserRoleLabel on UserRole {
  String get label {
    switch (this) {
      case UserRole.student:
        return 'Student';
      case UserRole.outsider:
        return 'Outsider';
      case UserRole.staff:
        return 'Staff';
      case UserRole.admin:
        return 'Admin';
    }
  }

  String get value => name;
}

UserRole userRoleFromValue(String? value) {
  final normalized = value?.trim().toLowerCase();
  return UserRole.values.firstWhere(
    (role) => role.value == normalized,
    orElse: () => UserRole.student,
  );
}

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.collegeId,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String? collegeId;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) {
      return email.isNotEmpty ? email[0].toUpperCase() : 'U';
    }
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  Map<String, Object?> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role.value,
      'collegeId': collegeId,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      uid: json['uid'] as String? ?? '',
      name: json['name'] as String? ?? 'EVENTIFY+ User',
      email: json['email'] as String? ?? '',
      role: userRoleFromValue(json['role'] as String?),
      collegeId: json['collegeId'] as String?,
    );
  }
}
