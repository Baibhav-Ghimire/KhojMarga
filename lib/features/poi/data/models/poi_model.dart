class PoiModel {
  final String id;
  final String name;
  final String type; // 'health_post', 'helipad', 'checkpost'
  final double lat;
  final double lng;
  final double elevation;
  final String notes;

  PoiModel({
    required this.id,
    required this.name,
    required this.type,
    required this.lat,
    required this.lng,
    required this.elevation,
    required this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'lat': lat,
      'lng': lng,
      'elevation': elevation,
      'notes': notes,
    };
  }

  factory PoiModel.fromJson(Map<String, dynamic> json) {
    return PoiModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 'checkpost',
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
      elevation: (json['elevation'] as num?)?.toDouble() ?? 0.0,
      notes: json['notes'] ?? '',
    );
  }

  static List<PoiModel> samplePois() {
    return [
      PoiModel(
        id: 'poi_1',
        name: 'Lukla Health Post',
        type: 'health_post',
        lat: 27.6856,
        lng: 86.7288,
        elevation: 2860,
        notes: 'Basic medical aid and oxygen support',
      ),
      PoiModel(
        id: 'poi_2',
        name: 'Namche Helipad',
        type: 'helipad',
        lat: 27.8033,
        lng: 86.7131,
        elevation: 3440,
        notes: 'Emergency evacuation landing zone',
      ),
      PoiModel(
        id: 'poi_3',
        name: 'Monjo Checkpost',
        type: 'checkpost',
        lat: 27.7331,
        lng: 86.7126,
        elevation: 2835,
        notes: 'Sagarmatha National Park entry permit verification',
      ),
      PoiModel(
        id: 'poi_4',
        name: 'Pangboche Health Clinic',
        type: 'health_post',
        lat: 27.8920,
        lng: 86.7840,
        elevation: 3985,
        notes: 'High-altitude sickness consultation',
      ),
    ];
  }
}
