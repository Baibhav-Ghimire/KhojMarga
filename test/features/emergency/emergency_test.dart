import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/emergency/data/emergency_info_repository.dart';
import 'package:khojmarga/features/emergency/domain/emergency_info.dart';
import 'package:khojmarga/features/emergency/domain/emergency_validators.dart';

EmergencyInfo _validInfo() => EmergencyInfo(
  bloodGroup: 'O+',
  allergies: 'Penicillin',
  medications: 'Acetazolamide 125 mg',
  insuranceNumber: 'POL-12345',
  contacts: const [
    EmergencyContact(
      name: 'Sita Timilsina',
      relationship: 'Mother',
      phone: '+977 9812345678',
    ),
  ],
);

void main() {
  group('EmergencyValidators fields', () {
    test('phone accepts common formats and rejects bad ones', () {
      expect(EmergencyValidators.phone('+977 9812345678'), isNull);
      expect(EmergencyValidators.phone('(061) 520-123'), isNull);
      expect(EmergencyValidators.phone(''), isNotNull);
      expect(EmergencyValidators.phone('12345'), isNotNull);
      expect(EmergencyValidators.phone('98abc45678'), isNotNull);
      expect(EmergencyValidators.phone('1234567890123456'), isNotNull);
    });

    test('blood group is optional but must be valid when given', () {
      expect(EmergencyValidators.bloodGroup(''), isNull);
      expect(EmergencyValidators.bloodGroup('AB-'), isNull);
      expect(EmergencyValidators.bloodGroup('C+'), isNotNull);
    });

    test('insurance number rules', () {
      expect(EmergencyValidators.insuranceNumber(''), isNull);
      expect(EmergencyValidators.insuranceNumber('POL-12345'), isNull);
      expect(EmergencyValidators.insuranceNumber('ab'), isNotNull);
      expect(EmergencyValidators.insuranceNumber('<script>'), isNotNull);
    });

    test('free text is length limited', () {
      final check = EmergencyValidators.freeText('Allergies');
      expect(check('x' * 300), isNull);
      expect(check('x' * 301), isNotNull);
    });

    test('normalizePhone keeps only digits and a leading +', () {
      expect(EmergencyValidators.normalizePhone('+977 (98) 123-4567'),
          '+977981234567');
      expect(EmergencyValidators.normalizePhone('061 520123'), '061520123');
    });
  });

  group('EmergencyValidators.validateInfo', () {
    test('accepts a complete valid card', () {
      expect(EmergencyValidators.validateInfo(_validInfo()), isNull);
    });

    test('accepts a blank card (everything is optional)', () {
      expect(EmergencyValidators.validateInfo(EmergencyInfo.empty), isNull);
    });

    test('rejects more than 5 contacts', () {
      final contacts = [
        for (var i = 0; i < 6; i++)
          EmergencyContact(
            name: 'Person $i',
            relationship: 'Friend',
            phone: '98000000${10 + i}',
          ),
      ];
      expect(
        EmergencyValidators.validateInfo(_validInfo().copyWith(contacts: contacts)),
        contains('up to 5'),
      );
    });

    test('rejects duplicate numbers written differently', () {
      final info = _validInfo().copyWith(
        contacts: const [
          EmergencyContact(name: 'A One', relationship: 'Friend', phone: '+977 9812345678'),
          EmergencyContact(name: 'B Two', relationship: 'Friend', phone: '+977-9812345678'),
        ],
      );
      expect(EmergencyValidators.validateInfo(info), contains('different phone'));
    });

    test('rejects a contact with a missing name', () {
      final info = _validInfo().copyWith(
        contacts: const [
          EmergencyContact(name: '', relationship: 'Friend', phone: '9812345678'),
        ],
      );
      expect(EmergencyValidators.validateInfo(info), isNotNull);
    });
  });

  group('EmergencyInfo map round trip', () {
    test('toMap/fromMap preserves everything', () {
      final original = _validInfo();
      final copy = EmergencyInfo.fromMap(original.toMap());
      expect(copy.bloodGroup, original.bloodGroup);
      expect(copy.allergies, original.allergies);
      expect(copy.medications, original.medications);
      expect(copy.insuranceNumber, original.insuranceNumber);
      expect(copy.contacts, original.contacts);
    });

    test('fromMap tolerates missing and malformed fields', () {
      final info = EmergencyInfo.fromMap({'contacts': 'nope', 'updatedAt': 5});
      expect(info.isBlank, isTrue);
      expect(info.updatedAt, isNull);
    });
  });

  group('LocalEmergencyInfoRepository (offline storage)', () {
    late Directory dir;
    late LocalEmergencyInfoRepository repo;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('khoj_emergency_test_');
      repo = LocalEmergencyInfoRepository(() async => dir);
    });

    test('loads an empty card when nothing was saved', () async {
      final info = await repo.load('user-1');
      expect(info.isBlank, isTrue);
      dir.deleteSync(recursive: true);
    });

    test('saves to disk and reads back with a fresh repository', () async {
      await repo.save('user-1', _validInfo());
      // A brand new instance proves the data came from disk, not memory.
      final reopened = LocalEmergencyInfoRepository(() async => dir);
      final info = await reopened.load('user-1');
      expect(info.bloodGroup, 'O+');
      expect(info.contacts.length, 1);
      expect(info.contacts.first.name, 'Sita Timilsina');
      expect(info.updatedAt, isNotNull);
      dir.deleteSync(recursive: true);
    });

    test('keeps each user\'s data separate', () async {
      await repo.save('user-1', _validInfo());
      final other = await repo.load('user-2');
      expect(other.isBlank, isTrue);
      dir.deleteSync(recursive: true);
    });

    test('refuses to save invalid data and leaves nothing behind', () async {
      final bad = _validInfo().copyWith(bloodGroup: 'ZZ');
      var threw = false;
      try {
        await repo.save('user-1', bad);
      } on ArgumentError {
        threw = true;
      }
      expect(threw, isTrue);
      expect((await repo.load('user-1')).isBlank, isTrue);
      dir.deleteSync(recursive: true);
    });

    test('reports corrupt files instead of crashing', () async {
      await repo.save('user-1', _validInfo());
      final file = dir
          .listSync()
          .whereType<File>()
          .firstWhere((f) => f.path.endsWith('.json'));
      file.writeAsStringSync('{not json');
      var message = '';
      try {
        await repo.load('user-1');
      } on EmergencyInfoStorageException catch (e) {
        message = e.message;
      }
      expect(message, contains('could not be read'));
      dir.deleteSync(recursive: true);
    });

    test('refuses to save without a signed-in user id', () async {
      var threw = false;
      try {
        await repo.save('  ', _validInfo());
      } on EmergencyInfoStorageException {
        threw = true;
      }
      expect(threw, isTrue);
      dir.deleteSync(recursive: true);
    });
  });
}
