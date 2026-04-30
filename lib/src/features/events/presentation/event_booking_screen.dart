import 'package:eventify/src/core/models/event_item.dart';
import 'package:eventify/src/core/models/registration_record.dart';
import 'package:eventify/src/core/network/app_api_service.dart';
import 'package:eventify/src/core/widgets/event_hero_banner.dart';
import 'package:eventify/src/features/auth/data/app_user.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class EventBookingScreen extends StatefulWidget {
  const EventBookingScreen({
    super.key,
    required this.event,
    this.user,
  });

  final EventItem event;
  final AppUser? user;

  @override
  State<EventBookingScreen> createState() => _EventBookingScreenState();
}

class _EventBookingScreenState extends State<EventBookingScreen> {
  RegistrationRecord? _registration;
  var _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            flexibleSpace: FlexibleSpaceBar(
              background: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: EventHeroBanner(event: widget.event),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Booking details', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 10),
                  Text(
                    'Students use their college ID barcode for attendance. Outsiders receive a unique QR code after booking.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20),
                  _BookingForm(event: widget.event, user: user),
                  if (_registration != null) ...[
                    const SizedBox(height: 20),
                    _AttendanceCredential(registration: _registration!),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: FilledButton(
          onPressed: user == null || _isSubmitting || _registration != null ? null : _register,
          child: _isSubmitting
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(_registration == null ? 'Confirm Booking' : 'Booking Confirmed'),
        ),
      ),
    );
  }

  Future<void> _register() async {
    final currentUser = widget.user;
    if (currentUser == null) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final registration = await AppApiService().registerForEvent(
        eventId: widget.event.id,
        userId: currentUser.uid,
        name: currentUser.name,
        email: currentUser.email,
        participantType: currentUser.role == UserRole.outsider ? 'outsider' : 'student',
        attendeeCode: currentUser.collegeId?.isNotEmpty == true ? currentUser.collegeId : currentUser.uid,
        interests: [widget.event.category, ...widget.event.tags],
      );

      if (!mounted) {
        return;
      }
      setState(() => _registration = registration);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event booked. Attendance credential issued.')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}

class _BookingForm extends StatelessWidget {
  const _BookingForm({
    required this.event,
    required this.user,
  });

  final EventItem event;
  final AppUser? user;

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
        children: [
          TextFormField(
            initialValue: user?.name ?? '',
            readOnly: user != null,
            decoration: const InputDecoration(
              labelText: 'Full name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            initialValue: user?.email ?? '',
            readOnly: user != null,
            decoration: const InputDecoration(
              labelText: 'Email address',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            initialValue: user?.collegeId ?? '',
            readOnly: user != null,
            decoration: const InputDecoration(
              labelText: 'College ID / barcode value',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: 14),
          _RoleChoice(user: user),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [event.category, ...event.tags].map((tag) => Chip(label: Text(tag))).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCredential extends StatelessWidget {
  const _AttendanceCredential({required this.registration});

  final RegistrationRecord registration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            registration.isOutsider ? 'Outsider QR code' : 'Student ID barcode value',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Text(
            registration.isOutsider
                ? 'Show this QR at the event entry point.'
                : 'Staff can scan your college ID card barcode. This value is also registered for duplicate-safe attendance.',
          ),
          const SizedBox(height: 16),
          if (registration.isOutsider)
            Center(
              child: QrImageView(
                data: registration.issuedQrToken,
                size: 220,
                backgroundColor: Colors.white,
              ),
            )
          else
            SelectableText(
              registration.attendeeCode ?? registration.userId,
              style: theme.textTheme.headlineSmall,
            ),
          const SizedBox(height: 14),
          SelectableText('Token: ${registration.issuedQrToken}'),
        ],
      ),
    );
  }
}

class _RoleChoice extends StatelessWidget {
  const _RoleChoice({required this.user});

  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: user?.role == UserRole.outsider ? 'Outsider' : 'Student',
      decoration: const InputDecoration(
        labelText: 'Participant type',
        prefixIcon: Icon(Icons.group_outlined),
      ),
      items: const [
        DropdownMenuItem(value: 'Student', child: Text('Student')),
        DropdownMenuItem(value: 'Outsider', child: Text('Outsider')),
      ],
      onChanged: null,
    );
  }
}
