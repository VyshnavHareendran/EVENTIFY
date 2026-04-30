import 'package:eventify/src/features/auth/presentation/auth_gate.dart';
import 'package:eventify/src/theme/app_theme.dart';
import 'package:flutter/material.dart';

class EventifyApp extends StatelessWidget {
  const EventifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EVENTIFY+',
      theme: AppTheme.light(),
      home: const AuthGate(),
    );
  }
}
