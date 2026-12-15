import 'package:flutter/material.dart';
import 'itinerary_editor_screen.dart';
import '../../data/models/itinerary_model.dart';

class ItineraryBuilderScreen extends StatelessWidget {
  final Itinerary? itinerary;

  const ItineraryBuilderScreen({super.key, this.itinerary});

  @override
  Widget build(BuildContext context) {
    return ItineraryEditorScreen(itinerary: itinerary);
  }
}
