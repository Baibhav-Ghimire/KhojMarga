import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../presentation/providers/first_aid_provider.dart';

class OfflineFirstAidScreen extends ConsumerWidget {
  const OfflineFirstAidScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guides = ref.watch(firstAidGuidesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Offline First Aid')),
      body: guides.when(
        data: (items) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Bundled offline guide. Seek professional or emergency medical care for severe or worsening symptoms.',
                ),
              ),
            ),
            for (final guide in items)
              Card(
                child: ExpansionTile(
                  title: Text(
                    guide.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  children: [
                    ListTile(
                      title: const Text('Symptoms'),
                      subtitle: Text(guide.symptoms.join(', ')),
                    ),
                    ListTile(
                      title: const Text('Immediate steps'),
                      subtitle: Text(
                        guide.immediateSteps
                            .asMap()
                            .entries
                            .map((entry) => '${entry.key + 1}. ${entry.value}')
                            .join('\n'),
                      ),
                    ),
                    ListTile(
                      title: const Text('Red flags'),
                      subtitle: Text(guide.redFlags.join(', ')),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        guide.medicalDisclaimer,
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }
}
