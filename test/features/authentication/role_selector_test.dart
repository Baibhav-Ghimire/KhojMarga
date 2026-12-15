import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/authentication/domain/user_role.dart';
import 'package:khojmarga/features/authentication/screens/register_screen.dart';
import 'package:khojmarga/features/authentication/services/auth_service.dart';
import 'package:khojmarga/features/authentication/widgets/role_selector.dart';

import '../../helpers/tracking_test_helpers.dart';

/// Widget tests for US 1.3: Trekker / Guide selection at signup.
void main() {
  group('RoleSelector', () {
    final formKey = GlobalKey<FormState>();
    final chosen = <UserRole>[];

    Future<void> pumpSelector(
      WidgetTester tester, {
      UserRole? value,
      bool enabled = true,
    }) async {
      chosen.clear();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: formKey,
                child: RoleSelector(
                  value: value,
                  enabled: enabled,
                  onChanged: chosen.add,
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('offers Trekker and Guide with descriptions', (tester) async {
      await pumpSelector(tester);

      expect(find.text("I'm joining as"), findsOneWidget);
      expect(find.text('Trekker'), findsOneWidget);
      expect(find.text('Guide'), findsOneWidget);
      expect(find.text('Discover, plan and track treks.'), findsOneWidget);
      expect(find.text('Lead groups and support trekkers.'), findsOneWidget);
    });

    testWidgets('nothing is selected at first', (tester) async {
      await pumpSelector(tester);
      expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
    });

    testWidgets('the form will not validate until a role is chosen', (
      tester,
    ) async {
      await pumpSelector(tester);

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();

      expect(find.text('Choose Trekker or Guide to continue'), findsOneWidget);
    });

    testWidgets('tapping a role selects it, reports it, and clears the '
        'error', (tester) async {
      await pumpSelector(tester);
      formKey.currentState!.validate();
      await tester.pump();

      await tester.tap(find.text('Guide'));
      await tester.pump();

      expect(chosen, [UserRole.guide]);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Choose Trekker or Guide to continue'), findsNothing);
    });

    testWidgets('the user can change their mind', (tester) async {
      await pumpSelector(tester);

      await tester.tap(find.text('Guide'));
      await tester.pump();
      await tester.tap(find.text('Trekker'));
      await tester.pump();

      expect(chosen, [UserRole.guide, UserRole.trekker]);
      // Only one option is ever marked selected.
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('an initial value starts selected and valid', (tester) async {
      await pumpSelector(tester, value: UserRole.trekker);

      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(formKey.currentState!.validate(), isTrue);
    });

    testWidgets('is inert while the form is busy', (tester) async {
      await pumpSelector(tester, enabled: false);

      await tester.tap(find.text('Guide'));
      await tester.pump();

      expect(chosen, isEmpty);
      expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
    });
  });

  group('RegisterScreen role integration', () {
    Future<void> pumpRegister(WidgetTester tester) async {
      useTallScreen(tester, height: 3000);
      await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
      await tester.pump();
    }

    // CustomTextField draws its label as a separate Text, so fields are
    // located by their placeholder (hint) text instead.
    Finder field(String hint) => find.widgetWithText(TextFormField, hint);

    testWidgets('shows the role picker on the signup form', (tester) async {
      await pumpRegister(tester);

      expect(find.byType(RoleSelector), findsOneWidget);
      expect(find.text('Create Your Account'), findsOneWidget);
    });

    testWidgets('submitting without a role shows the role error', (
      tester,
    ) async {
      await pumpRegister(tester);

      await tester.ensureVisible(find.text('Create Account'));
      await tester.tap(find.text('Create Account'));
      await tester.pump();

      expect(find.text('Choose Trekker or Guide to continue'), findsOneWidget);
    });

    testWidgets('registering as a Guide records the chosen role', (
      tester,
    ) async {
      await pumpRegister(tester);

      await tester.tap(find.text('Guide'));
      await tester.pump();
      await tester.enterText(field('Your full name'), 'Shreeya Timilsina');
      await tester.enterText(field('you@example.com'), 'shreeya@example.com');
      await tester.enterText(field('Min. 8 chars, upper, lower & number'), 'Trek1234');
      await tester.enterText(field('Re-enter your password'), 'Trek1234');
      await tester.ensureVisible(find.byType(Checkbox));
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.ensureVisible(find.text('Create Account'));
      await tester.tap(find.text('Create Account'));
      // The simulated backend takes 1.2 s.
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pump();

      expect(AuthService.instance.currentRole, UserRole.guide);
      expect(find.text('Go to Login'), findsOneWidget);
    });
  });
}
