import 'package:eventify/src/core/notifications/app_notification_service.dart';
import 'package:eventify/src/features/auth/data/app_user.dart';
import 'package:eventify/src/features/auth/data/auth_service.dart';
import 'package:eventify/src/features/auth/presentation/login_screen.dart';
import 'package:eventify/src/features/navigation/presentation/main_navigation_shell.dart';
import 'package:eventify/src/features/splash/presentation/splash_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        final firebaseUser = snapshot.data;
        if (firebaseUser == null) {
          return const LoginScreen();
        }

        return FutureBuilder<AppUser>(
          future: authService.getUserProfile(firebaseUser.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState != ConnectionState.done) {
              return const SplashScreen();
            }

            if (profileSnapshot.hasError || !profileSnapshot.hasData) {
              return _ProfileLoadError(
                message: profileSnapshot.error?.toString() ?? 'Unable to load your profile.',
              );
            }

            final appUser = profileSnapshot.data!;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              appNotificationService.registerUserDeviceToken(appUser);
            });

            return MainNavigationShell(user: appUser);
          },
        );
      },
    );
  }
}

class _ProfileLoadError extends StatelessWidget {
  const _ProfileLoadError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.manage_accounts_outlined, size: 48),
                const SizedBox(height: 16),
                Text('Profile unavailable', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: authService.signOut,
                  child: const Text('Back to Login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
