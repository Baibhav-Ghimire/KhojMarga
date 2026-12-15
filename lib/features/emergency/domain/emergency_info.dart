/// A person to call if the trekker is in trouble (US 1.5).
class EmergencyContact {
  final String name;
  final String relationship;
  final String phone;

  const EmergencyContact({
    required this.name,
    required this.relationship,
    required this.phone,
  });

  EmergencyContact copyWith({
    String? name,
    String? relationship,
    String? phone,
  }) {
    return EmergencyContact(
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      phone: phone ?? this.phone,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'relationship': relationship,
    'phone': phone,
  };

  factory EmergencyContact.fromMap(Map<String, dynamic> map) {
    return EmergencyContact(
      name: (map['name'] as String?) ?? '',
      relationship: (map['relationship'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is EmergencyContact &&
      other.name == name &&
      other.relationship == relationship &&
      other.phone == phone;

  @override
  int get hashCode => Object.hash(name, relationship, phone);
}

/// The emergency info card: blood group, allergies, medication, insurance
/// number and emergency contacts (US 1.5).
class EmergencyInfo {
  final String bloodGroup;
  final String allergies;
  final String medications;
  final String insuranceNumber;
  final List<EmergencyContact> contacts;
  final DateTime? updatedAt;

  EmergencyInfo({
    this.bloodGroup = '',
    this.allergies = '',
    this.medications = '',
    this.insuranceNumber = '',
    List<EmergencyContact> contacts = const [],
    this.updatedAt,
  }) : contacts = List.unmodifiable(contacts);

  static final EmergencyInfo empty = EmergencyInfo();

  /// True when nothing has been filled in yet.
  bool get isBlank =>
      bloodGroup.isEmpty &&
      allergies.isEmpty &&
      medications.isEmpty &&
      insuranceNumber.isEmpty &&
      contacts.isEmpty;

  EmergencyInfo copyWith({
    String? bloodGroup,
    String? allergies,
    String? medications,
    String? insuranceNumber,
    List<EmergencyContact>? contacts,
    DateTime? updatedAt,
  }) {
    return EmergencyInfo(
      bloodGroup: bloodGroup ?? this.bloodGroup,
      allergies: allergies ?? this.allergies,
      medications: medications ?? this.medications,
      insuranceNumber: insuranceNumber ?? this.insuranceNumber,
      contacts: contacts ?? this.contacts,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'bloodGroup': bloodGroup,
    'allergies': allergies,
    'medications': medications,
    'insuranceNumber': insuranceNumber,
    'contacts': contacts.map((c) => c.toMap()).toList(growable: false),
    'updatedAt': updatedAt?.toUtc().toIso8601String(),
  };

  factory EmergencyInfo.fromMap(Map<String, dynamic> map) {
    final rawContacts = map['contacts'];
    final updated = map['updatedAt'];
    return EmergencyInfo(
      bloodGroup: (map['bloodGroup'] as String?) ?? '',
      allergies: (map['allergies'] as String?) ?? '',
      medications: (map['medications'] as String?) ?? '',
      insuranceNumber: (map['insuranceNumber'] as String?) ?? '',
      contacts: rawContacts is List
          ? rawContacts
                .whereType<Map>()
                .map(
                  (m) => EmergencyContact.fromMap(Map<String, dynamic>.from(m)),
                )
                .toList()
          : const [],
      updatedAt: updated is String ? DateTime.tryParse(updated) : null,
    );
  }
}
