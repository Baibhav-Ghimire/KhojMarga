enum SafetyPOIType {
  healthPost('Health Post / Medical', '🏥', 'Medical clinic, emergency aid station'),
  helipad('Helipad / Evac Spot', '🚁', 'Emergency helicopter evacuation landing zone'),
  checkpost('Police / Permit Checkpost', '🛡️', 'TIMS / ACAP / National Park permit checkpoint'),
  shelter('Shelter & Teahouse', '🏕️', 'High altitude shelter or emergency lodge');

  final String label;
  final String icon;
  final String description;

  const SafetyPOIType(this.label, this.icon, this.description);

  static SafetyPOIType fromString(String val) {
    switch (val.toLowerCase()) {
      case 'healthpost':
      case 'health_post':
      case 'medical':
        return SafetyPOIType.healthPost;
      case 'helipad':
      case 'evacuation':
        return SafetyPOIType.helipad;
      case 'checkpost':
      case 'police':
      case 'permit':
        return SafetyPOIType.checkpost;
      case 'shelter':
      case 'teahouse':
      default:
        return SafetyPOIType.shelter;
    }
  }
}

class SafetyPOI {
  final String id;
  final String name;
  final SafetyPOIType type;
  final double latitude;
  final double longitude;
  final int altitudeMeters;
  final String regionId;
  final String description;
  final String contactPhone;
  final String operatingHours;
  final bool isAvailableOffline;
  final String notes;

  const SafetyPOI({
    required this.id,
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.altitudeMeters,
    required this.regionId,
    required this.description,
    required this.contactPhone,
    required this.operatingHours,
    this.isAvailableOffline = true,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'latitude': latitude,
      'longitude': longitude,
      'altitudeMeters': altitudeMeters,
      'regionId': regionId,
      'description': description,
      'contactPhone': contactPhone,
      'operatingHours': operatingHours,
      'isAvailableOffline': isAvailableOffline,
      'notes': notes,
    };
  }

  factory SafetyPOI.fromMap(Map<String, dynamic> map) {
    return SafetyPOI(
      id: map['id'] as String,
      name: map['name'] as String,
      type: SafetyPOIType.fromString(map['type'] as String? ?? 'shelter'),
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      altitudeMeters: (map['altitudeMeters'] as num? ?? 3000).toInt(),
      regionId: map['regionId'] as String? ?? 'annapurna',
      description: map['description'] as String? ?? '',
      contactPhone: map['contactPhone'] as String? ?? '+977-1-4200000',
      operatingHours: map['operatingHours'] as String? ?? '24/7',
      isAvailableOffline: map['isAvailableOffline'] as bool? ?? true,
      notes: map['notes'] as String? ?? '',
    );
  }
}
