import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/itinerary_day_model.dart';
import '../../data/models/itinerary_item_model.dart';

class DayBuilderWidget extends StatelessWidget {
  final List<ItineraryDay> days;
  final Function(List<ItineraryDay>) onChanged;

  const DayBuilderWidget({
    super.key,
    required this.days,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Day-by-Day Itinerary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ElevatedButton.icon(
              onPressed: () {
                final newDay = ItineraryDay(
                  dayNumber: days.length + 1,
                  title: 'Day ${days.length + 1}',
                  notes: '',
                  items: [],
                );
                final updated = List<ItineraryDay>.from(days)..add(newDay);
                onChanged(updated);
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Day'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        days.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24.0),
                child: Center(child: Text('No days added yet. Tap "Add Day" to begin.')),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: days.length,
                itemBuilder: (context, index) {
                  final day = days[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    child: ExpansionTile(
                      title: Text(
                        'Day ${day.dayNumber}: ${day.title}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('${day.items.length} activities scheduled'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Move Up
                          if (index > 0)
                            IconButton(
                              icon: const Icon(Icons.arrow_upward, size: 20),
                              onPressed: () {
                                final list = List<ItineraryDay>.from(days);
                                final item = list.removeAt(index);
                                list.insert(index - 1, item);
                                // Re-index dayNumbers
                                for (int i = 0; i < list.length; i++) {
                                  list[i] = list[i].copyWith(dayNumber: i + 1);
                                }
                                onChanged(list);
                              },
                            ),
                          // Move Down
                          if (index < days.length - 1)
                            IconButton(
                              icon: const Icon(Icons.arrow_downward, size: 20),
                              onPressed: () {
                                final list = List<ItineraryDay>.from(days);
                                final item = list.removeAt(index);
                                list.insert(index + 1, item);
                                // Re-index dayNumbers
                                for (int i = 0; i < list.length; i++) {
                                  list[i] = list[i].copyWith(dayNumber: i + 1);
                                }
                                onChanged(list);
                              },
                            ),
                          // Delete Day
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                            onPressed: () {
                              final list = List<ItineraryDay>.from(days)..removeAt(index);
                              // Re-index dayNumbers
                              for (int i = 0; i < list.length; i++) {
                                list[i] = list[i].copyWith(dayNumber: i + 1);
                              }
                              onChanged(list);
                            },
                          ),
                        ],
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextFormField(
                                initialValue: day.title,
                                decoration: const InputDecoration(labelText: 'Day Title (e.g. City Tour)'),
                                onChanged: (val) {
                                  final list = List<ItineraryDay>.from(days);
                                  list[index] = list[index].copyWith(title: val);
                                  onChanged(list);
                                },
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                initialValue: day.notes,
                                decoration: const InputDecoration(labelText: 'Day Notes / Tips'),
                                onChanged: (val) {
                                  final list = List<ItineraryDay>.from(days);
                                  list[index] = list[index].copyWith(notes: val);
                                  onChanged(list);
                                },
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Activities', style: TextStyle(fontWeight: FontWeight.bold)),
                                  TextButton.icon(
                                    onPressed: () {
                                      _showActivityDialog(context, null, (newItem) {
                                        final list = List<ItineraryDay>.from(days);
                                        final updatedItems = List<ItineraryItem>.from(list[index].items)..add(newItem);
                                        list[index] = list[index].copyWith(items: updatedItems);
                                        onChanged(list);
                                      });
                                    },
                                    icon: const Icon(Icons.add, size: 14),
                                    label: const Text('Add Activity'),
                                  ),
                                ],
                              ),
                              day.items.isEmpty
                                  ? const Text('No activities added for this day.', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey))
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: day.items.length,
                                      itemBuilder: (context, actIndex) {
                                        final act = day.items[actIndex];
                                        return ListTile(
                                          dense: true,
                                          title: Text('${act.time} - ${act.title}'),
                                          subtitle: Text('${act.location} (${act.description})'),
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.edit, size: 16, color: Colors.blue),
                                                onPressed: () {
                                                  _showActivityDialog(context, act, (updatedItem) {
                                                    final list = List<ItineraryDay>.from(days);
                                                    final updatedItems = List<ItineraryItem>.from(list[index].items);
                                                    updatedItems[actIndex] = updatedItem;
                                                    list[index] = list[index].copyWith(items: updatedItems);
                                                    onChanged(list);
                                                  });
                                                },
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                                                onPressed: () {
                                                  final list = List<ItineraryDay>.from(days);
                                                  final updatedItems = List<ItineraryItem>.from(list[index].items)..removeAt(actIndex);
                                                  list[index] = list[index].copyWith(items: updatedItems);
                                                  onChanged(list);
                                                },
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ],
    );
  }

  void _showActivityDialog(BuildContext context, ItineraryItem? item, Function(ItineraryItem) onSave) {
    final titleController = TextEditingController(text: item?.title ?? '');
    final descController = TextEditingController(text: item?.description ?? '');
    final timeController = TextEditingController(text: item?.time ?? '09:00 AM');
    final locController = TextEditingController(text: item?.location ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item == null ? 'Add Activity' : 'Edit Activity'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: timeController, decoration: const InputDecoration(labelText: 'Time (e.g. 09:00 AM)')),
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Activity Title')),
              TextField(controller: locController, decoration: const InputDecoration(labelText: 'Location')),
              TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isNotEmpty) {
                const uuid = Uuid();
                final newItem = ItineraryItem(
                  id: item?.id ?? uuid.v4(),
                  title: titleController.text.trim(),
                  description: descController.text.trim(),
                  time: timeController.text.trim(),
                  location: locController.text.trim(),
                );
                onSave(newItem);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
