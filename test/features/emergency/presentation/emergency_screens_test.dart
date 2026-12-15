import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/emergency/data/emergency_info_repository.dart';
import 'package:khojmarga/features/emergency/domain/emergency_info.dart';
import 'package:khojmarga/features/emergency/presentation/providers/emergency_providers.dart';
import 'package:khojmarga/features/emergency/presentation/screens/emergency_info_edit_screen.dart';
import 'package:khojmarga/features/emergency/presentation/screens/emergency_info_screen.dart';

import '../../../helpers/tracking_test_helpers.dart';

/// Stand-in for the on-device store, so the screens are tested in isolation.
class FakeEmergencyRepository implements EmergencyInfoRepository {
  EmergencyInfo stored = EmergencyInfo.empty;
  Object? loadError;
  Object? saveError;
  int saveCalls = 0;

  @override
  Future<EmergencyInfo> load(String userId) async {
    final error = loadError;
    if (error != null) throw error;
    return stored;
  }

  @override
  Future<void> save(String userId, EmergencyInfo info) async {
    saveCalls++;
    final error = saveError;
    if (error != null) throw error;
    stored = info.copyWith(updatedAt: DateTime(2026, 12, 15));
  }
}

EmergencyInfo filledInfo() => EmergencyInfo(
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
    EmergencyContact(
      name: 'Ram Thapa',
      relationship: 'Brother',
      phone: '9801234567',
    ),
  ],
);

/// Widget tests for US 1.5: emergency info card and contacts.
void main() {
  late FakeEmergencyRepository repository;
  late PlatformChannelRecorder platform;

  Future<void> pump(WidgetTester tester, Widget home, {double? height}) async {
    useTallScreen(tester, height: height ?? 2400);
    platform.install();
    addTearDown(platform.uninstall);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          emergencyInfoRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(home: home),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    repository = FakeEmergencyRepository();
    platform = PlatformChannelRecorder();
  });

  group('EmergencyInfoScreen', () {
    testWidgets('empty state invites the user to add info', (tester) async {
      await pump(tester, const EmergencyInfoScreen());

      expect(find.text('Emergency info'), findsOneWidget);
      expect(find.text('No emergency info yet'), findsOneWidget);
      expect(find.text('Add emergency info'), findsOneWidget);
      // Nothing to edit yet.
      expect(find.byTooltip('Edit emergency info'), findsNothing);
    });

    testWidgets('Add emergency info opens the edit form', (tester) async {
      await pump(tester, const EmergencyInfoScreen());

      await tester.tap(find.text('Add emergency info'));
      await tester.pumpAndSettle();

      expect(find.byType(EmergencyInfoEditScreen), findsOneWidget);
      expect(find.text('Edit emergency info'), findsOneWidget);
    });

    testWidgets('shows the full card and contacts, marked as offline', (
      tester,
    ) async {
      repository.stored = filledInfo();
      await pump(tester, const EmergencyInfoScreen());

      expect(find.text('Saved on this device. Available offline.'),
          findsOneWidget);
      expect(find.text('O+'), findsOneWidget);
      expect(find.text('Penicillin'), findsOneWidget);
      expect(find.text('Acetazolamide 125 mg'), findsOneWidget);
      expect(find.text('POL-12345'), findsOneWidget);
      expect(find.text('Sita Timilsina'), findsOneWidget);
      expect(find.text('Mother • +977 9812345678'), findsOneWidget);
      expect(find.text('Ram Thapa'), findsOneWidget);
      expect(find.byTooltip('Edit emergency info'), findsOneWidget);
    });

    testWidgets('blank fields read "None recorded" and a missing blood '
        'group reads "Not set"', (tester) async {
      repository.stored = EmergencyInfo(
        contacts: const [
          EmergencyContact(name: 'Ram Thapa', relationship: 'Brother', phone: '9801234567'),
        ],
      );
      await pump(tester, const EmergencyInfoScreen());

      expect(find.text('None recorded'), findsNWidgets(3));
      expect(find.text('Not set'), findsOneWidget);
      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('says so when no contact has been added', (tester) async {
      repository.stored = EmergencyInfo(bloodGroup: 'A+');
      await pump(tester, const EmergencyInfoScreen());

      expect(find.text('No emergency contacts added.'), findsOneWidget);
    });

    testWidgets('copying a contact number puts it on the clipboard', (
      tester,
    ) async {
      repository.stored = filledInfo();
      await pump(tester, const EmergencyInfoScreen());

      await tester.tap(find.byTooltip('Copy phone number').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(platform.clipboardText, '+977 9812345678');
      expect(find.text('Copied +977 9812345678'), findsOneWidget);
    });

    testWidgets('a storage failure shows the message and Try again', (
      tester,
    ) async {
      repository.loadError = const EmergencyInfoStorageException(
        'Your saved emergency info could not be read.',
      );
      await pump(tester, const EmergencyInfoScreen());

      expect(find.text('Your saved emergency info could not be read.'),
          findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      repository.loadError = null;
      repository.stored = filledInfo();
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Sita Timilsina'), findsOneWidget);
    });
  });

  group('EmergencyInfoEditScreen', () {
    Finder field(String label) => find.widgetWithText(TextFormField, label);

    Future<void> tapAddContact(WidgetTester tester) async {
      final button = find.textContaining('Add emergency contact');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    Future<void> tapSave(WidgetTester tester) async {
      final button = find.text('Save emergency info');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('starts empty with 0/5 contacts', (tester) async {
      await pump(tester, const EmergencyInfoEditScreen());

      expect(find.text('Edit emergency info'), findsOneWidget);
      expect(find.text('0/5'), findsOneWidget);
      expect(find.text('Add emergency contact'), findsOneWidget);
    });

    testWidgets('pre-fills the form from saved info', (tester) async {
      repository.stored = filledInfo();
      await pump(tester, const EmergencyInfoEditScreen());

      expect(find.text('Penicillin'), findsOneWidget);
      expect(find.text('Acetazolamide 125 mg'), findsOneWidget);
      expect(find.text('POL-12345'), findsOneWidget);
      expect(find.text('Sita Timilsina'), findsOneWidget);
      expect(find.text('2/5'), findsOneWidget);
    });

    testWidgets('an empty contact is rejected with field messages and '
        'nothing is saved', (tester) async {
      await pump(tester, const EmergencyInfoEditScreen());
      await tapAddContact(tester);

      await tapSave(tester);

      expect(find.text("Enter the contact's name"), findsOneWidget);
      expect(find.text('Enter your relationship (e.g. Mother)'),
          findsOneWidget);
      expect(find.text('Enter a phone number'), findsOneWidget);
      expect(repository.saveCalls, 0);
    });

    testWidgets('a too-short phone number is rejected', (tester) async {
      await pump(tester, const EmergencyInfoEditScreen());
      await tapAddContact(tester);
      await tester.enterText(field('Full name'), 'Sita Timilsina');
      await tester.enterText(field('Relationship'), 'Mother');
      await tester.enterText(field('Phone number'), '12345');

      await tapSave(tester);

      expect(find.text('Phone numbers have 7 to 15 digits'), findsOneWidget);
      expect(repository.saveCalls, 0);
    });

    testWidgets('an invalid insurance number is rejected', (tester) async {
      await pump(tester, const EmergencyInfoEditScreen());
      await tester.enterText(field('Insurance number'), '<>');

      await tapSave(tester);

      expect(find.text('Insurance number should be 4 to 30 characters'),
          findsOneWidget);
      expect(repository.saveCalls, 0);
    });

    testWidgets('duplicate phone numbers are rejected before saving', (
      tester,
    ) async {
      await pump(tester, const EmergencyInfoEditScreen());
      for (var i = 0; i < 2; i++) {
        await tapAddContact(tester);
      }
      final names = find.widgetWithText(TextFormField, 'Full name');
      final relations = find.widgetWithText(TextFormField, 'Relationship');
      final phones = find.widgetWithText(TextFormField, 'Phone number');
      for (var i = 0; i < 2; i++) {
        await tester.enterText(names.at(i), 'Person ${i + 1}');
        await tester.enterText(relations.at(i), 'Friend');
        await tester.enterText(phones.at(i), i == 0 ? '+977 9812345678' : '+977-9812345678');
      }

      await tapSave(tester);

      expect(find.text('Each contact needs a different phone number'),
          findsOneWidget);
      expect(repository.saveCalls, 0);
    });

    testWidgets('contacts are capped at five', (tester) async {
      await pump(tester, const EmergencyInfoEditScreen(), height: 5200);
      for (var i = 0; i < 5; i++) {
        await tapAddContact(tester);
      }

      expect(find.text('5/5'), findsOneWidget);
      expect(find.text('Contact limit reached'), findsOneWidget);
      // OutlinedButton.icon is a private subclass, which find.byType would
      // miss, so look it up through its label's ancestors instead.
      final limitButton = tester.widget<OutlinedButton>(
        find.ancestor(
          of: find.text('Contact limit reached'),
          matching: find.byWidgetPredicate((w) => w is OutlinedButton),
        ),
      );
      expect(limitButton.onPressed, isNull);
    });

    testWidgets('a contact can be removed', (tester) async {
      repository.stored = filledInfo();
      await pump(tester, const EmergencyInfoEditScreen());

      await tester.tap(find.byTooltip('Remove contact 1'));
      await tester.pumpAndSettle();

      expect(find.text('Sita Timilsina'), findsNothing);
      expect(find.text('Ram Thapa'), findsOneWidget);
      expect(find.text('1/5'), findsOneWidget);
    });

    testWidgets('a valid form saves, confirms, and closes', (tester) async {
      await pump(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const EmergencyInfoEditScreen(),
                  ),
                ),
                child: const Text('open form'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open form'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('O+').last);
      await tester.pumpAndSettle();
      await tester.enterText(field('Allergies'), 'Penicillin');
      await tester.enterText(field('Current medication'), 'Acetazolamide');
      await tester.enterText(field('Insurance number'), 'POL-12345');
      await tapAddContact(tester);
      await tester.enterText(field('Full name'), 'Sita Timilsina');
      await tester.enterText(field('Relationship'), 'Mother');
      await tester.enterText(field('Phone number'), '+977 9812345678');

      await tapSave(tester);

      expect(repository.saveCalls, 1);
      expect(repository.stored.bloodGroup, 'O+');
      expect(repository.stored.allergies, 'Penicillin');
      expect(repository.stored.medications, 'Acetazolamide');
      expect(repository.stored.insuranceNumber, 'POL-12345');
      expect(repository.stored.contacts.single.name, 'Sita Timilsina');
      expect(find.text('Emergency info saved on this device.'),
          findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(EmergencyInfoEditScreen), findsNothing);
    });

    testWidgets('a storage failure keeps the form open with an error', (
      tester,
    ) async {
      repository.saveError = const EmergencyInfoStorageException(
        'Could not save emergency info on this device.',
      );
      await pump(tester, const EmergencyInfoEditScreen());
      await tester.enterText(field('Allergies'), 'Penicillin');

      await tapSave(tester);

      expect(find.text('Could not save emergency info on this device.'),
          findsOneWidget);
      expect(find.byType(EmergencyInfoEditScreen), findsOneWidget);
      // The user's typing is not lost.
      expect(find.text('Penicillin'), findsOneWidget);
    });
  });
}
