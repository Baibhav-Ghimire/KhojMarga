import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga1/features/emergency/data/models/emergency_contact_model.dart';
import 'package:khojmarga1/features/emergency/data/models/emergency_info_model.dart';

void main() {
  group('EmergencyModel & Contact Tests', () {
    test('EmergencyContact serialization test', () {
      final contact = EmergencyContact(
        id: '1',
        name: 'John Doe',
        relationship: 'Brother',
        phone: '+1234567890',
        isPrimary: true,
      );

      final json = contact.toJson();
      final fromJson = EmergencyContact.fromJson(json);

      expect(fromJson.id, contact.id);
      expect(fromJson.name, contact.name);
      expect(fromJson.relationship, contact.relationship);
      expect(fromJson.phone, contact.phone);
      expect(fromJson.isPrimary, contact.isPrimary);
    });

    test('EmergencyInfo serialization test', () {
      final info = EmergencyInfo(
        bloodGroup: 'A+',
        allergies: ['Peanuts'],
        medications: ['Insulin'],
        insuranceNumber: 'INS12345',
        contacts: [],
        isSynced: true,
      );

      final json = info.toJson();
      final fromJson = EmergencyInfo.fromJson(json);

      expect(fromJson.bloodGroup, 'A+');
      expect(fromJson.allergies, ['Peanuts']);
      expect(fromJson.medications, ['Insulin']);
      expect(fromJson.insuranceNumber, 'INS12345');
      expect(fromJson.isSynced, true);
    });
  });
}
