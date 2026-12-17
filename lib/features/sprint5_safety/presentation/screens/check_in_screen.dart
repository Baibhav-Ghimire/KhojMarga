import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../emergency/presentation/providers/emergency_provider.dart';
import '../providers/check_in_provider.dart';

class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key});

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  DateTime? _expectedReturn;
  Duration _interval = const Duration(hours: 2);
  bool _saving = false;
  String? _error;

  Future<void> _pickReturn() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 1))),
    );
    if (time == null || !mounted) return;
    setState(() {
      _expectedReturn =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final checkIn = ref.watch(checkInProvider);
    final emergency = ref.watch(emergencyProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Safety Check-In')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Scheduled check-in',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _pickReturn,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(_expectedReturn == null
                        ? 'Set expected return'
                        : DateFormat.yMMMd().add_jm().format(_expectedReturn!)),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Duration>(
                    initialValue: _interval,
                    decoration: const InputDecoration(
                      labelText: 'Check-in interval',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: Duration(minutes: 30),
                        child: Text('Every 30 minutes'),
                      ),
                      DropdownMenuItem(
                        value: Duration(hours: 1),
                        child: Text('Every hour'),
                      ),
                      DropdownMenuItem(
                        value: Duration(hours: 2),
                        child: Text('Every 2 hours'),
                      ),
                      DropdownMenuItem(
                        value: Duration(hours: 4),
                        child: Text('Every 4 hours'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _interval = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  emergency.when(
                    data: (info) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${info.contacts.length} emergency contact(s) assigned'),
                        if (info.contacts.isEmpty)
                          const Text(
                            'Add an emergency contact before enabling monitoring.',
                            style: TextStyle(color: Colors.red),
                          ),
                      ],
                    ),
                    loading: () => const Text('Loading emergency contacts...'),
                    error: (_, _) => const Text('Emergency contacts unavailable'),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving
                          ? null
                          : () async {
                              final contacts = emergency.value?.contacts.length ?? 0;
                              setState(() => _saving = true);
                              final error =
                                  await ref.read(checkInProvider.notifier).enable(
                                        expectedReturn: _expectedReturn ??
                                            DateTime.fromMillisecondsSinceEpoch(0),
                                        interval: _interval,
                                        emergencyContactCount: contacts,
                                      );
                              if (mounted) {
                                setState(() {
                                  _saving = false;
                                  _error = error;
                                });
                              }
                            },
                      child: const Text('Enable active check-in'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          checkIn.when(
            data: (state) {
              if (!state.isActive) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No active check-in monitoring'),
                  ),
                );
              }
              final now = DateTime.now();
              final overdue =
                  state.nextCheckIn != null && state.nextCheckIn!.isBefore(now);
              final approaching = state.nextCheckIn != null &&
                  !overdue &&
                  state.nextCheckIn!.difference(now) <= const Duration(minutes: 30);
              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: overdue
                          ? Colors.red.shade100
                          : approaching
                              ? Colors.orange.shade100
                              : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      overdue
                          ? 'OVERDUE - Confirm you are safe now'
                          : approaching
                              ? 'Approaching check-in'
                              : 'Check-in monitoring active',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(state.lastCheckIn == null
                      ? 'Last Check-In: none'
                      : 'Last Check-In: ${DateFormat.yMMMd().add_jm().format(state.lastCheckIn!)}'),
                  Text(state.nextCheckIn == null
                      ? 'Next Scheduled Check-In: not set'
                      : 'Next Scheduled Check-In: ${DateFormat.yMMMd().add_jm().format(state.nextCheckIn!)}'),
                  Text(state.isSynced ? 'Synced' : 'Saved offline - pending sync'),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 220,
                    height: 220,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: const CircleBorder(),
                        textStyle: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: _saving
                          ? null
                          : () async {
                              setState(() => _saving = true);
                              await ref.read(checkInProvider.notifier).markSafe();
                              if (mounted) setState(() => _saving = false);
                            },
                      child: const Text("I'M SAFE"),
                    ),
                  ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => Text(error.toString()),
          ),
        ],
      ),
    );
  }
}
