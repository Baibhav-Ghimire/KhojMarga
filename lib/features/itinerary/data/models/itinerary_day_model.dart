import 'itinerary_item_model.dart';

class ItineraryDay {
  final int dayNumber;
  final String title;
  final String notes;
  final List<ItineraryItem> items;

  ItineraryDay({
    required this.dayNumber,
    required this.title,
    required this.notes,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'dayNumber': dayNumber,
      'title': title,
      'notes': notes,
      'items': items.map((i) => i.toJson()).toList(),
    };
  }

  factory ItineraryDay.fromJson(Map<String, dynamic> json) {
    return ItineraryDay(
      dayNumber: json['dayNumber'] ?? 1,
      title: json['title'] ?? '',
      notes: json['notes'] ?? '',
      items: (json['items'] as List<dynamic>?)
          ?.map((i) => ItineraryItem.fromJson(i as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  ItineraryDay copyWith({
    int? dayNumber,
    String? title,
    String? notes,
    List<ItineraryItem>? items,
  }) {
    return ItineraryDay(
      dayNumber: dayNumber ?? this.dayNumber,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      items: items ?? this.items,
    );
  }
}
