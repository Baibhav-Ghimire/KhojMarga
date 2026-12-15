import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../theme/app_theme.dart';
import '../../data/emergency_info_repository.dart';
import '../../domain/emergency_info.dart';
import '../../domain/emergency_validators.dart';
import '../providers/emergency_providers.dart';

class _ContactDraft {
  final TextEditingController name;
  final TextEditingController relationship;
  final TextEditingController phone;

  _ContactDraft([EmergencyContact? contact])
    : name = TextEditingController(text: contact?.name ?? ''),
      relationship = TextEditingController(text: contact?.relationship ?? ''),
      phone = TextEditingController(text: contact?.phone ?? '');

  EmergencyContact toContact() => EmergencyContact(
    name: name.text.trim(),
    relationship: relationship.text.trim(),
    phone: phone.text.trim(),
  );

  void dispose() {
    name.dispose();
    relationship.dispose();
    phone.dispose();
  }
}

/// Create / update the emergency profile (US 1.5).
class EmergencyInfoEditScreen extends ConsumerStatefulWidget {
  const EmergencyInfoEditScreen({super.key});

  @override
  ConsumerState<EmergencyInfoEditScreen> createState() =>
      _EmergencyInfoEditScreenState();
}

class _EmergencyInfoEditScreenState
    extends ConsumerState<EmergencyInfoEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _allergies;
  late final TextEditingController _medications;
  late final TextEditingController _insurance;
  late String _bloodGroup;
  final List<_ContactDraft> _contacts = [];
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final current =
        ref.read(emergencyInfoProvider).value ?? EmergencyInfo.empty;
    _allergies = TextEditingController(text: current.allergies);
    _medications = TextEditingController(text: current.medications);
    _insurance = TextEditingController(text: current.insuranceNumber);
    // A stored value outside the list would crash the dropdown.
    _bloodGroup = EmergencyValidators.bloodGroups.contains(current.bloodGroup)
        ? current.bloodGroup
        : '';
    for (final c in current.contacts) {
      _contacts.add(_ContactDraft(c));
    }
  }

  @override
  void dispose() {
    _allergies.dispose();
    _medications.dispose();
    _insurance.dispose();
    for (final c in _contacts) {
      c.dispose();
    }
    super.dispose();
  }

  void _addContact() {
    if (_contacts.length >= EmergencyValidators.maxContacts) return;
    setState(() => _contacts.add(_ContactDraft()));
  }

  void _removeContact(int index) {
    setState(() => _contacts.removeAt(index).dispose());
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final info = EmergencyInfo(
      bloodGroup: _bloodGroup,
      allergies: _allergies.text.trim(),
      medications: _medications.text.trim(),
      insuranceNumber: _insurance.text.trim(),
      contacts: _contacts.map((c) => c.toContact()).toList(),
    );
    final problem = EmergencyValidators.validateInfo(info);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(emergencyInfoProvider.notifier).save(info);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Emergency info saved on this device.')),
      );
      Navigator.of(context).pop();
    } on ArgumentError catch (e) {
      if (mounted) setState(() => _error = '${e.message}');
    } on EmergencyInfoStorageException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Something went wrong. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit emergency info')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  if (_error != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.errorContainer,
                          borderRadius: BorderRadius.circular(AppRadius.input),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                _error!,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  Text('Medical details', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    value: _bloodGroup,
                    decoration: const InputDecoration(
                      labelText: 'Blood group',
                      prefixIcon: Icon(Icons.bloodtype_outlined),
                    ),
                    items: [
                      const DropdownMenuItem(value: '', child: Text('Not set')),
                      for (final group in EmergencyValidators.bloodGroups)
                        DropdownMenuItem(value: group, child: Text(group)),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _bloodGroup = value ?? ''),
                    validator: EmergencyValidators.bloodGroup,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: _allergies,
                    enabled: !_saving,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: EmergencyValidators.maxFreeTextLength,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      labelText: 'Allergies',
                      hintText: 'e.g. Penicillin, peanuts',
                      prefixIcon: Icon(Icons.warning_amber_rounded),
                    ),
                    validator: EmergencyValidators.freeText('Allergies'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _medications,
                    enabled: !_saving,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: EmergencyValidators.maxFreeTextLength,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      labelText: 'Current medication',
                      hintText: 'e.g. Acetazolamide 125 mg',
                      prefixIcon: Icon(Icons.medication_outlined),
                    ),
                    validator: EmergencyValidators.freeText('Medication'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _insurance,
                    enabled: !_saving,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Insurance number',
                      prefixIcon: Icon(Icons.verified_user_outlined),
                    ),
                    validator: EmergencyValidators.insuranceNumber,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Emergency contacts',
                          style: textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        '${_contacts.length}/${EmergencyValidators.maxContacts}',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < _contacts.length; i++) ...[
                    _ContactCard(
                      key: ObjectKey(_contacts[i]),
                      index: i,
                      draft: _contacts[i],
                      enabled: !_saving,
                      onRemove: () => _removeContact(i),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  OutlinedButton.icon(
                    onPressed:
                        _saving ||
                            _contacts.length >= EmergencyValidators.maxContacts
                        ? null
                        : _addContact,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: Text(
                      _contacts.length >= EmergencyValidators.maxContacts
                          ? 'Contact limit reached'
                          : 'Add emergency contact',
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save emergency info'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final int index;
  final _ContactDraft draft;
  final bool enabled;
  final VoidCallback onRemove;

  const _ContactCard({
    super.key,
    required this.index,
    required this.draft,
    required this.enabled,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Contact ${index + 1}',
                    style: textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: 'Remove contact ${index + 1}',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: enabled ? onRemove : null,
                ),
              ],
            ),
            TextFormField(
              controller: draft.name,
              enabled: enabled,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: EmergencyValidators.contactName,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: draft.relationship,
              enabled: enabled,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Relationship',
                prefixIcon: Icon(Icons.family_restroom_rounded),
              ),
              validator: EmergencyValidators.relationship,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: draft.phone,
              enabled: enabled,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: '+977 98XXXXXXXX',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: EmergencyValidators.phone,
            ),
          ],
        ),
      ),
    );
  }
}
