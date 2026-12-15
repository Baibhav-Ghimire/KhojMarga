class ItineraryItem {
  final String id;
  final String title;
  final String description;
  final String time;
  final String location;

  ItineraryItem({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.location,
  });

  String get notes => description;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'time': time,
      'location': location,
    };
  }

  factory ItineraryItem.fromJson(Map<String, dynamic> json) {
    return ItineraryItem(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      time: json['time'] ?? '',
      location: json['location'] ?? '',
    );
  }

  ItineraryItem copyWith({
    String? id,
    String? title,
    String? description,
    String? time,
    String? location,
  }) {
    return ItineraryItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      time: time ?? this.time,
      location: location ?? this.location,
    );
  }
}
