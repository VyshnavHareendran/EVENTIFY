import 'package:eventify/src/core/widgets/animated_reveal.dart';
import 'package:eventify/src/core/widgets/section_header.dart';
import 'package:eventify/src/features/auth/data/app_user.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.user,
  });

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        const AnimatedReveal(
          child: SectionHeader(
            eyebrow: 'Profile',
            title: 'Participant identity, interests, and event history',
            body: 'Your Firebase account and Firestore role profile are active in this session.',
          ),
        ),
        const SizedBox(height: 18),
        AnimatedReveal(
          delay: const Duration(milliseconds: 90),
          child: _ProfileCard(user: user),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Color(0xFF0F766E),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  user.initials,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text('${user.email} - ${user.role.label}'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _ProfileRow(label: 'User ID', value: user.uid),
          const SizedBox(height: 10),
          _ProfileRow(label: 'College / Staff ID', value: user.collegeId ?? 'Not provided'),
          const SizedBox(height: 18),
          const Text('Participation history'),
          const SizedBox(height: 10),
          const Text('Event registrations can be attached to this authenticated user ID.'),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        ),
        Expanded(child: Text(value)),
      ],
    );
  }
}
