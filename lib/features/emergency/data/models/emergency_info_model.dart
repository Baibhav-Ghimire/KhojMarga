import 'emergency_contact_model.dart';

class EmergencyInfo {
  final String bloodGroup;
  final List<String> allergies;
  final List<String> medications;
  final String insuranceNumber;
  final List<EmergencyContact> contacts;
  final bool isSynced;
  final DateTime? lastUpdated;

  EmergencyInfo({
    required this.bloodGroup,
    required this.allergies,
    required this.medications,
    required this.insuranceNumber,
    required this.contacts,
    required this.isSynced,
    this.lastUpdated,
  });

  Map<String, dynamic> toJson() {
    return {
      'bloodGroup': bloodGroup,
      'allergies': allergies,
      'medications': medications,
      'insuranceNumber': insuranceNumber,
      'contacts': contacts.map((c) => c.toJson()).toList(),
      'isSynced': isSynced,
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }

  factory EmergencyInfo.fromJson(Map<String, dynamic> json) {
    return EmergencyInfo(
      bloodGroup: json['bloodGroup'] ?? '',
      allergies: List<String>.from(json['allergies'] ?? []),
      medications: List<String>.from(json['medications'] ?? []),
      insuranceNumber: json['insuranceNumber'] ?? '',
      contacts: (json['contacts'] as List<dynamic>?)
          ?.map((c) => EmergencyContact.fromJson(c as Map<String, dynamic>))
          .toList() ??
          [],
      isSynced: json['isSynced'] ?? false,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : null,
    );
  }

  EmergencyInfo copyWith({
    String? bloodGroup,
    List<String>? allergies,
    List<String>? medications,
    String? insuranceNumber,
    List<EmergencyContact>? contacts,
    bool? isSynced,
    DateTime? lastUpdated,
  }) {
    return EmergencyInfo(
      bloodGroup: bloodGroup ?? this.bloodGroup,
      allergies: allergies ?? this.allergies,
      medications: medications ?? this.medications,
      insuranceNumber: insuranceNumber ?? this.insuranceNumber,
      contacts: contacts ?? this.contacts,
      isSynced: isSynced ?? this.isSynced,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  factory EmergencyInfo.empty() {
    return EmergencyInfo(
      bloodGroup: 'O+',
      allergies: [],
      medications: [],
      insuranceNumber: '',
      contacts: [],
      isSynced: false,
      lastUpdated: DateTime.now(),
    );
  }
}
