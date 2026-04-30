import 'package:eventify/src/core/widgets/animated_reveal.dart';
import 'package:eventify/src/core/widgets/section_header.dart';
import 'package:flutter/material.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: const [
        AnimatedReveal(
          child: SectionHeader(
            eyebrow: 'Admin',
            title: 'Reports, capacity control, and event visibility',
            body: 'This screen keeps operational insights separate from discovery and attendance workflows.',
          ),
        ),
        SizedBox(height: 18),
        AnimatedReveal(
          delay: Duration(milliseconds: 80),
          child: _AdminPanel(),
        ),
      ],
    );
  }
}

class _AdminPanel extends StatelessWidget {
  const _AdminPanel();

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
        children: const [
          _AdminRow(label: 'Create events', value: 'Enabled'),
          SizedBox(height: 12),
          _AdminRow(label: 'Attendance reports', value: 'CSV / Excel'),
          SizedBox(height: 12),
          _AdminRow(label: 'Analytics summary', value: 'Live dashboard'),
          SizedBox(height: 12),
          _AdminRow(label: 'Certificates', value: 'Post-event generation'),
        ],
      ),
    );
  }
}

class _AdminRow extends StatelessWidget {
  const _AdminRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
