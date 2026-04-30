import 'dart:convert';

import 'package:eventify/src/core/models/event_item.dart';
import 'package:eventify/src/core/models/home_content.dart';
import 'package:eventify/src/core/models/registration_record.dart';
import 'package:eventify/src/core/models/recommended_event.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AppApiService {
  AppApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static Uri get _baseUri {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) {
      return _normalizeBaseUri(override);
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return _normalizeBaseUri('http://192.168.1.2:8000/api/v1/');
    }

    return _normalizeBaseUri('http://192.168.1.2:8000/api/v1/');
  }

  Future<Map<String, String>> _authHeaders() async {
    final user = FirebaseAuth.instance.currentUser;
    final token = await user?.getIdToken();
    if (token == null || token.isEmpty) {
      return const {'Content-Type': 'application/json'};
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<HomeContent> fetchHomeContent() async {
    final response = await _client.get(_baseUri.resolve('content/home'), headers: await _authHeaders());
    if (response.statusCode != 200) {
      throw Exception('Failed to load home content');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return HomeContent.fromJson(json);
  }

  Future<List<EventItem>> fetchEvents() async {
    final response = await _client.get(_baseUri.resolve('events'), headers: await _authHeaders());
    if (response.statusCode != 200) {
      throw Exception('Failed to load events');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final items = json['items'] as List<dynamic>? ?? [];
    return items.map((item) => EventItem.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<EventItem> createEvent({
    required String title,
    required String summary,
    required String description,
    required String venue,
    required String category,
    required DateTime startsAt,
    required int capacity,
    required List<String> tags,
    required String createdBy,
    List<int> gradientColors = const [0xFF143642, 0xFF0F766E, 0xFFF4B400],
  }) async {
    final response = await _client.post(
      _baseUri.resolve('events'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'title': title,
        'summary': summary,
        'description': description,
        'venue': venue,
        'category': category,
        'starts_at': startsAt.toUtc().toIso8601String(),
        'capacity': capacity,
        'tags': tags,
        'gradient_colors': gradientColors,
        'created_by': createdBy,
      }),
    );

    if (response.statusCode != 201) {
      final json = jsonDecode(response.body) as Map<String, dynamic>?;
      throw Exception(json?['detail']?.toString() ?? 'Failed to create event');
    }

    return EventItem.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<RecommendedEvent>> fetchRecommendedEvents(String userId) async {
    final response = await _client.get(
      _baseUri.resolve('recommendations/users/$userId/events'),
      headers: await _authHeaders(),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load recommended events');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final items = json['items'] as List<dynamic>? ?? [];
    return items.map((item) => RecommendedEvent.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<RegistrationRecord> registerForEvent({
    required String eventId,
    required String userId,
    required String name,
    required String email,
    required String participantType,
    String? attendeeCode,
    required List<String> interests,
  }) async {
    final response = await _client.post(
      _baseUri.resolve('registrations'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'event_id': eventId,
        'user_id': userId,
        'name': name,
        'email': email,
        'participant_type': participantType,
        'attendee_code': attendeeCode,
        'interests': interests,
      }),
    );

    if (response.statusCode != 201) {
      final json = jsonDecode(response.body) as Map<String, dynamic>?;
      throw Exception(json?['detail']?.toString() ?? 'Failed to register for event');
    }

    return RegistrationRecord.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<RegistrationRecord> markAttendance({
    required String eventId,
    required String verifierId,
    required String scanCode,
    required String verifierLocation,
  }) async {
    final response = await _client.post(
      _baseUri.resolve('registrations/attendance'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'event_id': eventId,
        'verifier_id': verifierId,
        'scan_code': scanCode,
        'verifier_location': verifierLocation,
      }),
    );

    if (response.statusCode != 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>?;
      throw Exception(json?['detail']?.toString() ?? 'Failed to mark attendance');
    }

    return RegistrationRecord.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<RegistrationRecord>> fetchRegistrations({String? eventId}) async {
    final uri = eventId == null
        ? _baseUri.resolve('registrations')
        : _baseUri.resolve('registrations?event_id=$eventId');
    final response = await _client.get(uri, headers: await _authHeaders());
    if (response.statusCode != 200) {
      throw Exception('Failed to load registrations');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final items = json['items'] as List<dynamic>? ?? [];
    return items.map((item) => RegistrationRecord.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> upsertDeviceToken({
    required String userId,
    required String token,
    required String platform,
  }) async {
    final response = await _client.post(
      _baseUri.resolve('notifications/tokens'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'user_id': userId,
        'token': token,
        'platform': platform,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to save notification token');
    }
  }
}

Uri _normalizeBaseUri(String value) {
  final normalized = value.endsWith('/') ? value : '$value/';
  return Uri.parse(normalized);
}
