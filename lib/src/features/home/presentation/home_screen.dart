import 'package:eventify/src/core/models/home_content.dart';
import 'package:eventify/src/core/models/event_item.dart';
import 'package:eventify/src/core/models/registration_record.dart';
import 'package:eventify/src/core/network/app_api_service.dart';
import 'package:eventify/src/core/widgets/animated_reveal.dart';
import 'package:eventify/src/core/widgets/section_header.dart';
import 'package:eventify/src/features/auth/data/app_user.dart';
import 'package:eventify/src/features/dashboard/presentation/widgets/event_card.dart';
import 'package:eventify/src/features/dashboard/presentation/widgets/role_card.dart';
import 'package:eventify/src/features/dashboard/presentation/widgets/stat_card.dart';
import 'package:eventify/src/features/events/presentation/event_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.user,
  });

  final AppUser user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<_HomePayload> _payloadFuture;
  bool _reminderShown = false;

  @override
  void initState() {
    super.initState();
    _payloadFuture = _loadPayload();
  }

  Future<_HomePayload> _loadPayload() async {
    final apiService = AppApiService();
    final content = await apiService.fetchHomeContent();

    if (widget.user.role != UserRole.student && widget.user.role != UserRole.outsider) {
      return _HomePayload(
        content: content,
        eventsToShow: content.featuredEvents,
        registrationsByEventId: const {},
        reminderEvents: const [],
      );
    }

    final allEvents = await apiService.fetchEvents();
    final registrations = await apiService.fetchRegistrations();
    final userRegistrations = registrations.where((registration) => registration.userId == widget.user.uid).toList();
    final registeredEventIds = userRegistrations.map((registration) => registration.eventId).toSet();
    final registrationsByEventId = <String, RegistrationRecord>{
      for (final registration in userRegistrations) registration.eventId: registration,
    };

    final registeredEvents =
        allEvents.where((event) => registeredEventIds.contains(event.id) && !event.isCompleted).toList();
    final now = DateTime.now();
    final reminderCutoff = now.add(const Duration(days: 1));
    final reminderEvents = registeredEvents
        .where(
          (event) =>
              event.startsAt != null && event.startsAt!.isAfter(now) && !event.startsAt!.isAfter(reminderCutoff),
        )
        .toList();
    return _HomePayload(
      content: content,
      eventsToShow: registeredEvents,
      registrationsByEventId: registrationsByEventId,
      reminderEvents: reminderEvents,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_HomePayload>(
      future: _payloadFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const _LoadFailure(message: 'Unable to load dashboard content from backend.');
        }

        final payload = snapshot.data!;
        if (!_reminderShown && payload.reminderEvents.isNotEmpty) {
          _reminderShown = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) {
              return;
            }
            final titles = payload.reminderEvents.map((event) => event.title).join(', ');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Reminder: Your event is within 1 day - $titles'),
                duration: const Duration(seconds: 6),
              ),
            );
          });
        }
        return _HomeContentView(
          content: payload.content,
          user: widget.user,
          eventsToShow: payload.eventsToShow,
          registrationsByEventId: payload.registrationsByEventId,
        );
      },
    );
  }
}

class _HomeContentView extends StatelessWidget {
  const _HomeContentView({
    required this.content,
    required this.user,
    required this.eventsToShow,
    required this.registrationsByEventId,
  });

  final HomeContent content;
  final AppUser user;
  final List<EventItem> eventsToShow;
  final Map<String, RegistrationRecord> registrationsByEventId;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final statsColumns = width > 1100 ? 4 : width > 760 ? 2 : 1;
    final roleColumns = width > 1100 ? 4 : width > 820 ? 2 : 1;
    final showRegisteredOnly = user.role == UserRole.student || user.role == UserRole.outsider;
    final showStaffAdminSections = user.role == UserRole.staff || user.role == UserRole.admin;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const SliverToBoxAdapter(child: _HeroSection()),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          sliver: SliverToBoxAdapter(
            child: AnimatedReveal(
              delay: const Duration(milliseconds: 120),
              child: showRegisteredOnly
                  ? _StudentOutsiderStats(
                      activeEventsCount: eventsToShow.length,
                      attendanceRate: _attendanceRateForUser(registrationsByEventId.values.toList()),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: content.metrics.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: statsColumns,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        mainAxisExtent: 144,
                      ),
                      itemBuilder: (context, index) => StatCard(stat: content.metrics[index]),
                    ),
            ),
          ),
        ),
        if (!showRegisteredOnly && showStaffAdminSections)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            sliver: SliverToBoxAdapter(
              child: AnimatedReveal(
                delay: const Duration(milliseconds: 180),
                child: const SectionHeader(
                  eyebrow: 'Role System',
                  title: 'Every flow maps to a clear operator',
                  body:
                      'Students, outsiders, staff, and admins each get purpose-built actions instead of generic screens.',
                ),
              ),
            ),
          ),
        if (!showRegisteredOnly && showStaffAdminSections)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverToBoxAdapter(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: content.roles.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: roleColumns,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 214,
                ),
                itemBuilder: (context, index) => AnimatedReveal(
                  delay: Duration(milliseconds: 220 + (index * 90)),
                  child: RoleCard(role: content.roles[index]),
                ),
              ),
            ),
          ),
        if (showStaffAdminSections)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            sliver: SliverToBoxAdapter(
              child: AnimatedReveal(
                delay: const Duration(milliseconds: 300),
                child: _CreateEventSection(user: user),
              ),
            ),
          ),
        if (!showStaffAdminSections)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            sliver: SliverToBoxAdapter(
              child: AnimatedReveal(
                delay: const Duration(milliseconds: 320),
                child: SectionHeader(
                  eyebrow: 'Momentum',
                  title: showRegisteredOnly ? 'Your registered events' : 'Featured experiences',
                  body: showRegisteredOnly
                      ? 'Track events you have already registered for.'
                      : 'Surface high-value events, recommendation signals, and capacity health before users have to search.',
                  actionLabel: 'See all',
                ),
              ),
            ),
          ),
        if (!showStaffAdminSections)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: eventsToShow.isEmpty
                ? const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('No registered events yet. Register from the Events page.'),
                    ),
                  )
                : SliverList.builder(
                    itemCount: eventsToShow.length,
                    itemBuilder: (context, index) => AnimatedReveal(
                      delay: Duration(milliseconds: 360 + (index * 100)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          EventCard(
                            eventsToShow[index],
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => EventDetailScreen(event: eventsToShow[index], user: user),
                                ),
                              );
                            },
                          ),
                          if (user.role == UserRole.outsider &&
                              registrationsByEventId.containsKey(eventsToShow[index].id)) ...[
                            const SizedBox(height: 10),
                            _OutsiderScannerCard(registration: registrationsByEventId[eventsToShow[index].id]!),
                          ],
                        ],
                      ),
                    ),
                  ),
          ),
      ],
    );
  }
}

class _HomePayload {
  const _HomePayload({
    required this.content,
    required this.eventsToShow,
    required this.registrationsByEventId,
    required this.reminderEvents,
  });

  final HomeContent content;
  final List<EventItem> eventsToShow;
  final Map<String, RegistrationRecord> registrationsByEventId;
  final List<EventItem> reminderEvents;
}

double _attendanceRateForUser(List<RegistrationRecord> registrations) {
  if (registrations.isEmpty) {
    return 0;
  }
  final attendedCount = registrations.where((registration) => registration.attendanceMarked).length;
  return attendedCount / registrations.length;
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: AnimatedReveal(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: const LinearGradient(
              colors: [Color(0xFF143642), Color(0xFF0F766E), Color(0xFFF4B400)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: const [
                  Chip(label: Text('FastAPI Backbone')),
                  Chip(label: Text('Firebase Auth + FCM')),
                  Chip(label: Text('Attendance Intelligence')),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Club operations, attendance verification, and student engagement with more signal and less manual work.',
                style: theme.textTheme.headlineLarge?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(
                'Frontend content is now loaded from backend-owned data instead of local demo lists.',
                style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.86)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadFailure extends StatelessWidget {
  const _LoadFailure({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}

class _StudentOutsiderStats extends StatelessWidget {
  const _StudentOutsiderStats({
    required this.activeEventsCount,
    required this.attendanceRate,
  });

  final int activeEventsCount;
  final double attendanceRate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final attendancePercent = (attendanceRate * 100).round();
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Active Events', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text('$activeEventsCount', style: theme.textTheme.headlineSmall),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Attendance Rate', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text('$attendancePercent%', style: theme.textTheme.headlineSmall),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OutsiderScannerCard extends StatelessWidget {
  const _OutsiderScannerCard({required this.registration});

  final RegistrationRecord registration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'THIS IS YOUR SCANNER FOR EVENT',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Center(
            child: QrImageView(
              data: registration.issuedQrToken,
              size: 170,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Use this unique QR for attendance. Duplicate scans are blocked.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _CreateEventSection extends StatefulWidget {
  const _CreateEventSection({required this.user});

  final AppUser user;

  @override
  State<_CreateEventSection> createState() => _CreateEventSectionState();
}

class _CreateEventSectionState extends State<_CreateEventSection> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _summaryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _venueController = TextEditingController();
  final _categoryController = TextEditingController();
  final _capacityController = TextEditingController(text: '100');
  final _tagsController = TextEditingController();

  DateTime? _startsAt;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _descriptionController.dispose();
    _venueController.dispose();
    _categoryController.dispose();
    _capacityController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              eyebrow: 'Event Admin',
              title: 'Add event',
              body: 'Created events will appear in the Events page.',
            ),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (value) => (value == null || value.trim().length < 4) ? 'Min 4 chars' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _summaryController,
              decoration: const InputDecoration(labelText: 'Summary'),
              validator: (value) => (value == null || value.trim().length < 8) ? 'Min 8 chars' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (value) => (value == null || value.trim().length < 12) ? 'Min 12 chars' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _venueController,
              decoration: const InputDecoration(labelText: 'Venue'),
              validator: (value) => (value == null || value.trim().length < 2) ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(labelText: 'Category'),
              validator: (value) => (value == null || value.trim().length < 2) ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _capacityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Capacity'),
              validator: (value) {
                final parsed = int.tryParse(value ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Enter valid capacity';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _tagsController,
              decoration: const InputDecoration(labelText: 'Tags (comma separated)'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickStartDateTime,
              icon: const Icon(Icons.schedule_outlined),
              label: Text(
                _startsAt == null
                    ? 'Pick start date & time'
                    : 'Starts: ${_startsAt!.toLocal().toString().substring(0, 16)}',
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: Text(_isSubmitting ? 'Adding...' : 'Add Event'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickStartDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (time == null || !mounted) {
      return;
    }

    setState(() {
      _startsAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_startsAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select start date and time')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final capacity = int.parse(_capacityController.text.trim());
      final tags = _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();

      await AppApiService().createEvent(
        title: _titleController.text.trim(),
        summary: _summaryController.text.trim(),
        description: _descriptionController.text.trim(),
        venue: _venueController.text.trim(),
        category: _categoryController.text.trim(),
        startsAt: _startsAt!,
        capacity: capacity,
        tags: tags,
        createdBy: widget.user.uid,
      );

      if (!mounted) {
        return;
      }
      _titleController.clear();
      _summaryController.clear();
      _descriptionController.clear();
      _venueController.clear();
      _categoryController.clear();
      _capacityController.text = '100';
      _tagsController.clear();
      setState(() => _startsAt = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event added. Check Events page.')),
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
