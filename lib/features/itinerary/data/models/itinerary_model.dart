import 'itinerary_day_model.dart';

class Itinerary {
  final String id;
  final String title;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final List<ItineraryDay> days;
  final bool isSynced;
  final DateTime? lastUpdated;

  Itinerary({
    required this.id,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.isSynced,
    this.lastUpdated,
  });

  factory Itinerary.empty() {
    return Itinerary(
      id: '',
      title: '',
      destination: '',
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 1)),
      days: [],
      isSynced: false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'destination': destination,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'days': days.map((d) => d.toJson()).toList(),
      'isSynced': isSynced,
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }

  factory Itinerary.fromJson(Map<String, dynamic> json) {
    return Itinerary(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      destination: json['destination'] ?? '',
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'])
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'])
          : DateTime.now().add(const Duration(days: 3)),
      days: (json['days'] as List<dynamic>?)
          ?.map((d) => ItineraryDay.fromJson(d as Map<String, dynamic>))
          .toList() ??
          [],
      isSynced: json['isSynced'] ?? false,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : null,
    );
  }

  Itinerary copyWith({
    String? id,
    String? title,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    List<ItineraryDay>? days,
    bool? isSynced,
    DateTime? lastUpdated,
  }) {
    return Itinerary(
      id: id ?? this.id,
      title: title ?? this.title,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      days: days ?? this.days,
      isSynced: isSynced ?? this.isSynced,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  static List<ItineraryDay> reindexDays(List<ItineraryDay> days) {
    List<ItineraryDay> reindexed = [];
    for (int i = 0; i < days.length; i++) {
      reindexed.add(days[i].copyWith(dayNumber: i + 1));
    }
    return reindexed;
  }
}
