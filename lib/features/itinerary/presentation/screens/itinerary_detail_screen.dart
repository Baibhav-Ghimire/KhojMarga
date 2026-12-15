import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/itinerary_provider.dart';
import '../../data/models/itinerary_model.dart';
import 'itinerary_editor_screen.dart';

class ItineraryDetailScreen extends ConsumerWidget {
  final String itineraryId;

  const ItineraryDetailScreen({super.key, required this.itineraryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itinerariesState = ref.watch(itinerariesProvider);

    return itinerariesState.when(
      data: (list) {
        final itinerary = list.firstWhere(
          (i) => i.id == itineraryId,
          orElse: () => Itinerary.empty(),
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(itinerary.title.isNotEmpty ? itinerary.title : 'Itinerary Detail'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ItineraryEditorScreen(itinerary: itinerary),
                    ),
                  );
                },
                tooltip: 'Edit Itinerary',
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  itinerary.destination,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                ),
                const SizedBox(height: 8),
                Text(
                  'Dates: ${DateFormat('yyyy-MM-dd').format(itinerary.startDate)} to ${DateFormat('yyyy-MM-dd').format(itinerary.endDate)}',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  'Itinerary Days',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                itinerary.days.isEmpty
                    ? const Text('No days recorded yet.')
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: itinerary.days.length,
                        itemBuilder: (context, index) {
                          final day = itinerary.days[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Day ${day.dayNumber}: ${day.title}',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  if (day.notes.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(day.notes, style: const TextStyle(color: Colors.grey)),
                                  ],
                                  const SizedBox(height: 8),
                                  ...day.items.map((item) {
                                    return ListTile(
                                      dense: true,
                                      leading: const Icon(Icons.location_on, size: 16),
                                      title: Text(item.title),
                                      subtitle: Text(item.notes),
                                      trailing: Text(item.time),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Itinerary Detail')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, st) => Scaffold(
        appBar: AppBar(title: const Text('Itinerary Detail')),
        body: Center(child: Text('Error: $err')),
      ),
    );
  }
}
