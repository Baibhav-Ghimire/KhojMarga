import 'package:flutter/material.dart';
import '../models/trek_model.dart';

class TrekDetailScreen extends StatelessWidget {
  final TrekModel trek;

  const TrekDetailScreen({
    super.key,
    required this.trek,
  });

  @override
  Widget build(BuildContext context) {
    final orderedItinerary = [...trek.itinerary]..sort((a, b) => a.day.compareTo(b.day));

    return Scaffold(
      appBar: AppBar(title: Text(trek.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trek.name,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('${trek.region} • ${trek.difficulty} • ${trek.durationDays} days'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(
                          avatar: const Icon(Icons.landscape, size: 18),
                          label: Text('Max Altitude: ${trek.maxAltitude} m'),
                        ),
                        Chip(
                          avatar: const Icon(Icons.wb_sunny_outlined, size: 18),
                          label: Text('Best Season: ${trek.bestSeason}'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Required Permits',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (trek.requiredPermits.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('No permits required.'),
                ),
              )
            else
              ...trek.requiredPermits.map(
                    (permit) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.badge_outlined),
                    title: Text('${permit.code} — ${permit.name}'),
                    subtitle: permit.notes.isNotEmpty
                        ? Text('Fee: ${permit.fee}\n${permit.notes}')
                        : Text('Fee: ${permit.fee}'),
                    isThreeLine: permit.notes.isNotEmpty,
                  ),
                ),
              ),
            const SizedBox(height: 20),
            Text(
              'Itinerary',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...orderedItinerary.map(
                  (dayItem) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            child: Text(
                              '${dayItem.day}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              dayItem.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(dayItem.description),
                      if (dayItem.altitudeMeters != null || dayItem.distanceKm != null) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          children: [
                            if (dayItem.altitudeMeters != null)
                              Text('${dayItem.altitudeMeters} m'),
                            if (dayItem.distanceKm != null)
                              Text('${dayItem.distanceKm}'),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}