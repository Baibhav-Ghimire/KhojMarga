import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/emergency_info_model.dart';
import '../../data/models/emergency_contact_model.dart';
import '../../validation/emergency_validator.dart';
import '../../../../core/utils/validators.dart';

class EmergencyEditDialog extends StatefulWidget {
  final EmergencyInfo emergencyInfo;
  final Function(EmergencyInfo) onSave;

  const EmergencyEditDialog({
    super.key,
    required this.emergencyInfo,
    required this.onSave,
  });

  @override
  State<EmergencyEditDialog> createState() => _EmergencyEditDialogState();
}

class _EmergencyEditDialogState extends State<EmergencyEditDialog> {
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
    return AlertDialog(
      title: const Text('Edit Emergency Profile'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
              const SizedBox(height: 12),
              TextFormField(
                controller: _insuranceController,
                decoration: const InputDecoration(labelText: 'Insurance Policy Number'),
                validator: (val) => Validators.validateRequired(val, 'Insurance Number'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _allergiesController,
                decoration: const InputDecoration(labelText: 'Allergies (comma separated)'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _medicationsController,
                decoration: const InputDecoration(labelText: 'Medications (comma separated)'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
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
              widget.onSave(updated);
              Navigator.pop(context);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class ContactEditDialog extends StatefulWidget {
  final EmergencyContact? contact;
  final Function(EmergencyContact) onSave;

  const ContactEditDialog({
    super.key,
    this.contact,
    required this.onSave,
  });

  @override
  State<ContactEditDialog> createState() => _ContactEditDialogState();
}

class _ContactEditDialogState extends State<ContactEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _relationshipController;
  late TextEditingController _phoneController;
  late bool _isPrimary;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.contact?.name ?? '');
    _relationshipController = TextEditingController(text: widget.contact?.relationship ?? '');
    _phoneController = TextEditingController(text: widget.contact?.phone ?? '');
    _isPrimary = widget.contact?.isPrimary ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _relationshipController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.contact == null ? 'Add Emergency Contact' : 'Edit Contact'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: EmergencyValidator.validateContactName,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _relationshipController,
                decoration: const InputDecoration(labelText: 'Relationship'),
                validator: (val) => Validators.validateRequired(val, 'Relationship'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone Number'),
                keyboardType: TextInputType.phone,
                validator: EmergencyValidator.validateContactPhone,
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Primary Contact'),
                value: _isPrimary,
                onChanged: (val) => setState(() => _isPrimary = val),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              const uuid = Uuid();
              final contact = EmergencyContact(
                id: widget.contact?.id ?? uuid.v4(),
                name: _nameController.text.trim(),
                relationship: _relationshipController.text.trim(),
                phone: _phoneController.text.trim(),
                isPrimary: _isPrimary,
              );
              widget.onSave(contact);
              Navigator.pop(context);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
