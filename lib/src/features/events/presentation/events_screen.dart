import 'package:eventify/src/core/models/home_content.dart';
import 'package:eventify/src/core/models/event_item.dart';
import 'package:eventify/src/core/models/recommended_event.dart';
import 'package:eventify/src/core/network/app_api_service.dart';
import 'package:eventify/src/core/widgets/animated_reveal.dart';
import 'package:eventify/src/core/widgets/section_header.dart';
import 'package:eventify/src/features/auth/data/app_user.dart';
import 'package:eventify/src/features/dashboard/presentation/widgets/event_card.dart';
import 'package:eventify/src/features/events/presentation/event_detail_screen.dart';
import 'package:flutter/material.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({
    super.key,
    required this.user,
  });

  final AppUser user;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  late final Future<HomeContent> _contentFuture;
  late final Future<List<RecommendedEvent>> _recommendationsFuture;
  late final Future<List<EventItem>> _eventsFuture;

  @override
  void initState() {
    super.initState();
    final apiService = AppApiService();
    _contentFuture = apiService.fetchHomeContent();
    _recommendationsFuture = apiService.fetchRecommendedEvents(widget.user.uid);
    _eventsFuture = _loadEventsForPage(apiService);
  }

  Future<List<EventItem>> _loadEventsForPage(AppApiService apiService) async {
    final events = await apiService.fetchEvents();
    if (widget.user.role != UserRole.student && widget.user.role != UserRole.outsider) {
      return events;
    }

    final registrations = await apiService.fetchRegistrations();
    final registeredEventIds = registrations
        .where((registration) => registration.userId == widget.user.uid)
        .map((registration) => registration.eventId)
        .toSet();
    return events.where((event) => !registeredEventIds.contains(event.id)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: Future.wait<dynamic>([_contentFuture, _eventsFuture]),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('Unable to load events from backend.'));
        }

        final data = snapshot.data!;
        final content = data[0] as HomeContent;
        final events = data[1] as List<EventItem>;

        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const AnimatedReveal(
              child: SectionHeader(
                eyebrow: 'Discovery',
                title: 'Smart recommendations with visible reasoning',
                body: 'Show users why an event is worth their time instead of only showing a flat list.',
              ),
            ),
            const SizedBox(height: 16),
            _PersonalizedRecommendations(future: _recommendationsFuture, user: widget.user),
            const SizedBox(height: 16),
            AnimatedReveal(
              delay: const Duration(milliseconds: 80),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF143642),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recommendation signals',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    ...content.recommendationSignals.map(
                      (signal) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_awesome_outlined, color: Colors.white),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                signal,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (events.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No events available to register right now.'),
              )
            else
              ...List.generate(
                events.length,
                (index) => AnimatedReveal(
                  delay: Duration(milliseconds: 140 + (index * 100)),
                  child: EventCard(
                    events[index],
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => EventDetailScreen(event: events[index], user: widget.user),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PersonalizedRecommendations extends StatelessWidget {
  const _PersonalizedRecommendations({
    required this.future,
    required this.user,
  });

  final Future<List<RecommendedEvent>> future;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<RecommendedEvent>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }

        final items = snapshot.data ?? [];
        if (snapshot.hasError || items.isEmpty) {
          return const SizedBox.shrink();
        }

        return AnimatedReveal(
          delay: const Duration(milliseconds: 70),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                eyebrow: 'AI Match',
                title: 'Recommended for you',
                body: 'These events are ranked from your previous registrations, attendance, tags, categories, and selected interests.',
              ),
              const SizedBox(height: 14),
              ...items.take(3).map(
                    (item) => _RecommendedEventTile(item: item, user: user),
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _RecommendedEventTile extends StatelessWidget {
  const _RecommendedEventTile({
    required this.item,
    required this.user,
  });

  final RecommendedEvent item;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (item.score * 100).round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => EventDetailScreen(event: item.event, user: user),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(item.event.title, style: theme.textTheme.titleLarge),
                  ),
                  Chip(label: Text('$percent% match')),
                ],
              ),
              const SizedBox(height: 8),
              Text('${item.event.category} - ${item.event.venue}'),
              const SizedBox(height: 10),
              ...item.reasons.map(
                (reason) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.auto_awesome_outlined, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(reason)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
