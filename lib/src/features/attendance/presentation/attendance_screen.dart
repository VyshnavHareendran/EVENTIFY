import 'package:eventify/src/core/models/event_item.dart';
import 'package:eventify/src/core/models/registration_record.dart';
import 'package:eventify/src/core/network/app_api_service.dart';
import 'package:eventify/src/core/widgets/animated_reveal.dart';
import 'package:eventify/src/core/widgets/section_header.dart';
import 'package:eventify/src/features/auth/data/app_user.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({
    super.key,
    required this.user,
  });

  final AppUser user;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _apiService = AppApiService();
  final _manualCodeController = TextEditingController();
  final _locationController = TextEditingController();
  late Future<List<EventItem>> _eventsFuture;
  Future<List<RegistrationRecord>>? _registrationsFuture;
  EventItem? _selectedEvent;
  var _scannerOpen = false;
  var _isMarking = false;
  String? _lastScanCode;

  @override
  void initState() {
    super.initState();
    _eventsFuture = _apiService.fetchEvents();
    _registrationsFuture = _apiService.fetchRegistrations();
  }

  @override
  void dispose() {
    _manualCodeController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        const AnimatedReveal(
          child: SectionHeader(
            eyebrow: 'Attendance',
            title: 'Scan student IDs and outsider QR codes',
            body: 'Each registration can be marked present once. Duplicate scans are rejected by the backend.',
          ),
        ),
        const SizedBox(height: 18),
        AnimatedReveal(
          delay: const Duration(milliseconds: 80),
          child: _EventSelector(
            future: _eventsFuture,
            selectedEvent: _selectedEvent,
            onChanged: (event) {
              setState(() {
                _selectedEvent = event;
                _registrationsFuture = _apiService.fetchRegistrations(eventId: event?.id);
              });
            },
          ),
        ),
        const SizedBox(height: 18),
        AnimatedReveal(
          delay: const Duration(milliseconds: 120),
          child: _ScanPanel(
            scannerOpen: _scannerOpen,
            isMarking: _isMarking,
            manualCodeController: _manualCodeController,
            locationController: _locationController,
            onToggleScanner: () => setState(() => _scannerOpen = !_scannerOpen),
            onDetect: _handleDetectedCode,
            onManualSubmit: () => _markAttendance(_manualCodeController.text),
          ),
        ),
        const SizedBox(height: 18),
        AnimatedReveal(
          delay: const Duration(milliseconds: 160),
          child: _AttendanceList(future: _registrationsFuture),
        ),
      ],
    );
  }

  Future<void> _handleDetectedCode(String? code) async {
    if (code == null || code.trim().isEmpty || code == _lastScanCode || _isMarking) {
      return;
    }
    _lastScanCode = code;
    await _markAttendance(code);
  }

  Future<void> _markAttendance(String rawCode) async {
    final event = _selectedEvent;
    final scanCode = rawCode.trim();
    if (event == null) {
      _showMessage('Select an event before scanning.');
      return;
    }
    if (scanCode.isEmpty) {
      _showMessage('Scan or enter a QR/barcode value.');
      return;
    }
    final verifierLocation = _locationController.text.trim();
    if (verifierLocation.isEmpty) {
      _showMessage('Enter verifier location (must match event venue).');
      return;
    }

    setState(() => _isMarking = true);
    try {
      final marked = await _apiService.markAttendance(
        eventId: event.id,
        verifierId: widget.user.uid,
        scanCode: scanCode,
        verifierLocation: verifierLocation,
      );
      _manualCodeController.clear();
      setState(() {
        _registrationsFuture = _apiService.fetchRegistrations(eventId: event.id);
      });
      _showMessage('${marked.name} marked present.');
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _isMarking = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _EventSelector extends StatelessWidget {
  const _EventSelector({
    required this.future,
    required this.selectedEvent,
    required this.onChanged,
  });

  final Future<List<EventItem>> future;
  final EventItem? selectedEvent;
  final ValueChanged<EventItem?> onChanged;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<EventItem>>(
      future: future,
      builder: (context, snapshot) {
        final events = snapshot.data ?? [];

        return DropdownButtonFormField<EventItem>(
          value: selectedEvent,
          decoration: const InputDecoration(
            labelText: 'Event',
            prefixIcon: Icon(Icons.event_available_outlined),
          ),
          items: events
              .map(
                (event) => DropdownMenuItem(
                  value: event,
                  child: Text(event.title),
                ),
              )
              .toList(),
          onChanged: events.isEmpty ? null : onChanged,
        );
      },
    );
  }
}

class _ScanPanel extends StatelessWidget {
  const _ScanPanel({
    required this.scannerOpen,
    required this.isMarking,
    required this.manualCodeController,
    required this.locationController,
    required this.onToggleScanner,
    required this.onDetect,
    required this.onManualSubmit,
  });

  final bool scannerOpen;
  final bool isMarking;
  final TextEditingController manualCodeController;
  final TextEditingController locationController;
  final VoidCallback onToggleScanner;
  final ValueChanged<String?> onDetect;
  final VoidCallback onManualSubmit;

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
              Expanded(child: Text('Scanner', style: Theme.of(context).textTheme.titleLarge)),
              FilledButton.icon(
                onPressed: onToggleScanner,
                icon: Icon(scannerOpen ? Icons.close : Icons.qr_code_scanner_outlined),
                label: Text(scannerOpen ? 'Close' : 'Open'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (scannerOpen)
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 260,
                child: MobileScanner(
                  onDetect: (capture) {
                    final code = capture.barcodes.isEmpty ? null : capture.barcodes.first.rawValue;
                    onDetect(code);
                  },
                ),
              ),
            ),
          const SizedBox(height: 14),
          TextField(
            controller: locationController,
            decoration: const InputDecoration(
              labelText: 'Verifier location (exact venue)',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: manualCodeController,
            decoration: const InputDecoration(
              labelText: 'Manual QR / student barcode value',
              prefixIcon: Icon(Icons.keyboard_outlined),
            ),
            onSubmitted: (_) => onManualSubmit(),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isMarking ? null : onManualSubmit,
              icon: const Icon(Icons.check_circle_outline),
              label: Text(isMarking ? 'Marking...' : 'Mark Attendance'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceList extends StatelessWidget {
  const _AttendanceList({required this.future});

  final Future<List<RegistrationRecord>>? future;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: FutureBuilder<List<RegistrationRecord>>(
        future: future,
        builder: (context, snapshot) {
          final rows = snapshot.data ?? [];
          final present = rows.where((row) => row.attendanceMarked).length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Attendance report', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('$present/${rows.length} marked present'),
              const SizedBox(height: 14),
              if (snapshot.connectionState != ConnectionState.done)
                const Center(child: CircularProgressIndicator())
              else if (rows.isEmpty)
                const Text('No registrations found for this event yet.')
              else
                ...rows.map((row) => _AttendanceRow(row: row)),
            ],
          );
        },
      ),
    );
  }
}

class _AttendanceRow extends StatelessWidget {
  const _AttendanceRow({required this.row});

  final RegistrationRecord row;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(row.attendanceMarked ? Icons.verified_outlined : Icons.pending_actions_outlined),
      title: Text(row.name),
      subtitle: Text('${row.participantType} - ${row.attendeeCode ?? row.userId}'),
      trailing: Chip(label: Text(row.attendanceMarked ? 'Present' : 'Pending')),
    );
  }
}
