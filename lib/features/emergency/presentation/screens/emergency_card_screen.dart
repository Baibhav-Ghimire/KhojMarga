import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/emergency_provider.dart';
import '../widgets/emergency_card_widget.dart';
import '../widgets/contact_list_widget.dart';
import '../widgets/emergency_status_banner.dart';
import 'edit_emergency_info_screen.dart';
import '../widgets/emergency_edit_dialog.dart';

class EmergencyCardScreen extends ConsumerWidget {
  const EmergencyCardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emergencyState = ref.watch(emergencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Info & Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              emergencyState.whenData((info) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditEmergencyInfoScreen(emergencyInfo: info),
                  ),
                );
              });
            },
            tooltip: 'Edit Emergency Profile',
          ),
        ],
      ),
      body: emergencyState.when(
        data: (info) => Column(
          children: [
            EmergencyStatusBanner(
              isSynced: info.isSynced,
              onSyncTap: () => ref.read(emergencyProvider.notifier).loadEmergencyInfo(),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(emergencyProvider.notifier).loadEmergencyInfo(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EmergencyCardWidget(
                        emergencyInfo: info,
                        onEditPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditEmergencyInfoScreen(emergencyInfo: info),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      ContactListWidget(
                        contacts: info.contacts,
                        onAddContact: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => ContactEditDialog(
                              onSave: (contact) {
                                ref.read(emergencyProvider.notifier).addContact(contact);
                              },
                            ),
                          );
                        },
                        onEditContact: (contact) {
                          showDialog(
                            context: context,
                            builder: (ctx) => ContactEditDialog(
                              contact: contact,
                              onSave: (updated) {
                                ref.read(emergencyProvider.notifier).updateContact(updated);
                              },
                            ),
                          );
                        },
                        onDeleteContact: (id) {
                          ref.read(emergencyProvider.notifier).deleteContact(id);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text('Error: $err'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.read(emergencyProvider.notifier).loadEmergencyInfo(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
