import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../theme/app_theme.dart';
import '../../../../widgets/trek_states.dart';
import '../../domain/emergency_info.dart';
import '../providers/emergency_providers.dart';
import 'emergency_info_edit_screen.dart';

/// Emergency info card + contacts (US 1.5). Reads from on-device storage, so
/// it opens instantly and works with no network.
class EmergencyInfoScreen extends ConsumerWidget {
  const EmergencyInfoScreen({super.key});

  void _edit(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const EmergencyInfoEditScreen()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(emergencyInfoProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency info'),
        actions: [
          if (info.value != null && !info.value!.isBlank)
            IconButton(
              tooltip: 'Edit emergency info',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _edit(context),
            ),
        ],
      ),
      body: info.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => TrekErrorState(
          message: error.toString(),
          onRetry: () => ref.read(emergencyInfoProvider.notifier).load(),
        ),
        data: (data) {
          if (data.isBlank) {
            return TrekEmptyState(
              icon: Icons.medical_services_outlined,
              title: 'No emergency info yet',
              subtitle: 'Add your blood group, allergies, medication, insurance number and emergency contacts. They stay on this device so rescuers can read them offline.',
              actionLabel: 'Add emergency info',
              onAction: () => _edit(context),
            );
          }
          return _EmergencyCard(info: data);
        },
      ),
    );
  }
}

class _EmergencyCard extends StatelessWidget {
  final EmergencyInfo info;

  const _EmergencyCard({required this.info});

  Future<void> _copy(BuildContext context, String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Copied $phone')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    color: AppColors.onPrimaryContainer,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Saved on this device. Available offline.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.errorContainer,
                            borderRadius: BorderRadius.circular(AppRadius.card),
                          ),
                          child: Semantics(
                            label: info.bloodGroup.isEmpty
                                ? 'Blood group not set'
                                : 'Blood group ${info.bloodGroup}',
                            excludeSemantics: true,
                            child: Text(
                              info.bloodGroup.isEmpty ? '?' : info.bloodGroup,
                              style: textTheme.headlineMedium?.copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Blood group', style: textTheme.titleMedium),
                              Text(
                                info.bloodGroup.isEmpty
                                    ? 'Not set'
                                    : 'Share this with medical staff',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: AppSpacing.xxl),
                    _InfoRow(
                      icon: Icons.warning_amber_rounded,
                      label: 'Allergies',
                      value: info.allergies,
                    ),
                    _InfoRow(
                      icon: Icons.medication_outlined,
                      label: 'Medication',
                      value: info.medications,
                    ),
                    _InfoRow(
                      icon: Icons.verified_user_outlined,
                      label: 'Insurance no.',
                      value: info.insuranceNumber,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Emergency contacts', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            if (info.contacts.isEmpty)
              Text(
                'No emergency contacts added.',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < info.contacts.length; i++) ...[
                      if (i > 0)
                        const Divider(
                          height: 1,
                          color: AppColors.outlineVariant,
                        ),
                      ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.primaryContainer,
                          child: Icon(
                            Icons.person_outline_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                        title: Text(info.contacts[i].name),
                        subtitle: Text(
                          '${info.contacts[i].relationship} • ${info.contacts[i].phone}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Copy phone number',
                          icon: const Icon(Icons.copy_rounded),
                          onPressed: () =>
                              _copy(context, info.contacts[i].phone),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? 'None recorded' : value,
                  style: textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
