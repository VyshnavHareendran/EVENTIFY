import 'package:eventify/src/core/models/event_item.dart';
import 'package:eventify/src/core/network/app_api_service.dart';
import 'package:eventify/src/core/widgets/event_hero_banner.dart';
import 'package:eventify/src/features/auth/data/app_user.dart';
import 'package:eventify/src/features/events/presentation/event_booking_screen.dart';
import 'package:flutter/material.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.event,
    this.user,
  });

  final EventItem event;
  final AppUser? user;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _isCheckingRegistration = false;
  bool _isRegistered = false;

  @override
  void initState() {
    super.initState();
    _refreshRegistrationStatus();
  }

  Future<void> _refreshRegistrationStatus() async {
    final currentUser = widget.user;
    if (currentUser == null) {
      return;
    }

    setState(() => _isCheckingRegistration = true);
    try {
      final registrations = await AppApiService().fetchRegistrations();
      if (!mounted) {
        return;
      }
      setState(() {
        _isRegistered = registrations.any(
          (registration) => registration.userId == currentUser.uid && registration.eventId == widget.event.id,
        );
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isRegistered = false);
    } finally {
      if (mounted) {
        setState(() => _isCheckingRegistration = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 360,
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
                  Text(widget.event.title, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 10),
                  Text(widget.event.description, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 20),
                  _InfoPanel(event: widget.event),
                  const SizedBox(height: 20),
                  Text('Why join', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  const _ReasonTile(
                    title: 'Smart recommendation match',
                    body: 'The event aligns with previously tracked interests and similar participation history.',
                  ),
                  const _ReasonTile(
                    title: 'Attendance-ready flow',
                    body: 'Entry validation is already built for staff scanners and participant-side identity.',
                  ),
                  const _ReasonTile(
                    title: 'Certificate support',
                    body: 'Completion data can move directly into certificate generation and verification.',
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isRegistered || _isCheckingRegistration
                          ? null
                          : () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => EventBookingScreen(event: widget.event, user: widget.user),
                                ),
                              );
                              if (!mounted) {
                                return;
                              }
                              await _refreshRegistrationStatus();
                            },
                      child: Text(
                        _isRegistered
                            ? 'Event Booked'
                            : _isCheckingRegistration
                                ? 'Checking...'
                                : 'Book This Event',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.event});

  final EventItem event;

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
          _InfoRow(label: 'Venue', value: event.venue),
          const SizedBox(height: 14),
          _InfoRow(label: 'Schedule', value: event.dateLabel),
          const SizedBox(height: 14),
          _InfoRow(label: 'Capacity', value: '${event.registered}/${event.capacity} filled'),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}

class _ReasonTile extends StatelessWidget {
  const _ReasonTile({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
            const SizedBox(height: 6),
            Text(body),
          ],
        ),
      ),
    );
  }
}
