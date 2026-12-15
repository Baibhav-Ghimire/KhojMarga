import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../data/models/itinerary_model.dart';
import '../../data/models/itinerary_day_model.dart';
import '../providers/itinerary_provider.dart';
import '../widgets/day_builder_widget.dart';
import '../../validation/itinerary_validator.dart';

class ItineraryEditorScreen extends ConsumerStatefulWidget {
  final Itinerary? itinerary;

  const ItineraryEditorScreen({super.key, this.itinerary});

  @override
  ConsumerState<ItineraryEditorScreen> createState() => _ItineraryEditorScreenState();
}

class _ItineraryEditorScreenState extends ConsumerState<ItineraryEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _destinationController;
  late DateTime _startDate;
  late DateTime _endDate;
  late List<ItineraryDay> _days;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.itinerary?.title ?? '');
    _destinationController = TextEditingController(text: widget.itinerary?.destination ?? '');
    _startDate = widget.itinerary?.startDate ?? DateTime.now();
    _endDate = widget.itinerary?.endDate ?? DateTime.now().add(const Duration(days: 3));
    _days = List<ItineraryDay>.from(widget.itinerary?.days ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.itinerary == null ? 'Create Itinerary' : 'Edit Itinerary'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveItinerary,
            tooltip: 'Save Itinerary',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Itinerary Title'),
                validator: ItineraryValidator.validateTitle,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _destinationController,
                decoration: const InputDecoration(labelText: 'Destination'),
                validator: ItineraryValidator.validateDestination,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Start Date'),
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _startDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) {
                            setState(() => _startDate = picked);
                          }
                        },
                        child: Text(dateFormat.format(_startDate)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'End Date'),
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _endDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) {
                            setState(() => _endDate = picked);
                          }
                        },
                        child: Text(dateFormat.format(_endDate)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              DayBuilderWidget(
                days: _days,
                onChanged: (updatedDays) {
                  setState(() {
                    _days = updatedDays;
                  });
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveItinerary,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Itinerary'),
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

  void _saveItinerary() {
    if (_formKey.currentState!.validate()) {
      const uuid = Uuid();
      final reindexedDays = Itinerary.reindexDays(_days);

      final itinerary = Itinerary(
        id: widget.itinerary?.id ?? uuid.v4(),
        title: _titleController.text.trim(),
        destination: _destinationController.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
        days: reindexedDays,
        isSynced: false,
      );

      ref.read(itinerariesProvider.notifier).saveItinerary(itinerary);
      Navigator.pop(context);
    }
  }
}
