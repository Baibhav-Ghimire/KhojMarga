import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/itinerary_provider.dart';
import '../widgets/itinerary_card_widget.dart';
import 'itinerary_detail_screen.dart';
import 'itinerary_editor_screen.dart';

class ItineraryListScreen extends ConsumerWidget {
  const ItineraryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itinerariesState = ref.watch(itinerariesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Itineraries'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(itinerariesProvider.notifier).loadItineraries(),
            tooltip: 'Refresh & Sync',
          ),
        ],
      ),
      body: itinerariesState.when(
        data: (list) => list.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.luggage, size: 64, color: Colors.teal),
                    const SizedBox(height: 16),
                    const Text('No itineraries found.', style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ItineraryEditorScreen(),
                          ),
                        );
                      },
                      child: const Text('Create Itinerary'),
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: () => ref.read(itinerariesProvider.notifier).loadItineraries(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final itinerary = list[index];
                    return ItineraryCardWidget(
                      itinerary: itinerary,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ItineraryDetailScreen(itineraryId: itinerary.id),
                          ),
                        );
                      },
                      onDelete: () {
                        ref.read(itinerariesProvider.notifier).deleteItinerary(itinerary.id);
                      },
                    );
                  },
                ),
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
                onPressed: () => ref.read(itinerariesProvider.notifier).loadItineraries(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ItineraryEditorScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
        tooltip: 'Add Itinerary',
      ),
    );
  }
}
