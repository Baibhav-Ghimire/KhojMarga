import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/emergency_info_model.dart';
import '../providers/emergency_provider.dart';

class EditEmergencyInfoScreen extends ConsumerStatefulWidget {
  final EmergencyInfo emergencyInfo;

  const EditEmergencyInfoScreen({super.key, required this.emergencyInfo});

  @override
  ConsumerState<EditEmergencyInfoScreen> createState() => _EditEmergencyInfoScreenState();
}

class _EditEmergencyInfoScreenState extends ConsumerState<EditEmergencyInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _bloodGroup;
  late TextEditingController _insuranceController;
  late TextEditingController _allergiesController;
  late TextEditingController _medicationsController;

  @override
  void initState() {
    super.initState();
    _bloodGroup = widget.emergencyInfo.bloodGroup.isNotEmpty ? widget.emergencyInfo.bloodGroup : 'O+';
    _insuranceController = TextEditingController(text: widget.emergencyInfo.insuranceNumber);
    _allergiesController = TextEditingController(text: widget.emergencyInfo.allergies.join(', '));
    _medicationsController = TextEditingController(text: widget.emergencyInfo.medications.join(', '));
  }

  @override
  void dispose() {
    _insuranceController.dispose();
    _allergiesController.dispose();
    _medicationsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Emergency Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _save,
            tooltip: 'Save',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                value: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'].contains(_bloodGroup)
                    ? _bloodGroup
                    : 'O+',
                decoration: const InputDecoration(labelText: 'Blood Group'),
                items: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                    .map((bg) => DropdownMenuItem(value: bg, child: Text(bg)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _bloodGroup = val);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _insuranceController,
                decoration: const InputDecoration(
                  labelText: 'Insurance Policy Number',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _allergiesController,
                decoration: const InputDecoration(
                  labelText: 'Allergies (comma separated)',
                  hintText: 'e.g. Peanuts, Penicillin',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _medicationsController,
                decoration: const InputDecoration(
                  labelText: 'Medications (comma separated)',
                  hintText: 'e.g. Aspirin, Insulin',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Emergency Info'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final allergies = _allergiesController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final medications = _medicationsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final updated = widget.emergencyInfo.copyWith(
        bloodGroup: _bloodGroup,
        insuranceNumber: _insuranceController.text.trim(),
        allergies: allergies,
        medications: medications,
      );

      ref.read(emergencyProvider.notifier).updateEmergencyInfo(updated);
      Navigator.pop(context);
    }
  }
}
