import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:khojmarga/features/sprint5_safety/data/datasources/pending_sos_local_datasource.dart';
import 'package:khojmarga/features/sprint5_safety/data/models/pending_sos_alert.dart';
import 'package:khojmarga/features/sprint5_safety/data/repositories/first_aid_repository.dart';
import 'package:khojmarga/features/sprint5_safety/domain/ams_risk_advisor.dart';
import 'package:khojmarga/features/sprint5_safety/domain/check_in_validator.dart';
import 'package:khojmarga/features/sprint5_safety/domain/inactivity_controller.dart';
import 'package:khojmarga/features/sprint5_safety/domain/sos_countdown.dart';

void main() {
  group('US 5.5 inactivity', () {
    test('stationary threshold prompts once', () {
      final controller = InactivityController(
        stationaryThreshold: const Duration(minutes: 5),
        promptTimeout: const Duration(minutes: 2),
      );
      final start = DateTime.utc(2026);
      controller.updateLocation(now: start, isStationary: true);
      controller.updateLocation(
        now: start.add(const Duration(minutes: 5)),
        isStationary: true,
      );
      expect(controller.phase, InactivityPhase.prompted);
    });

    test('movement resets prompt and OK cancels escalation', () {
      final controller = InactivityController(
        stationaryThreshold: const Duration(minutes: 1),
        promptTimeout: const Duration(minutes: 2),
      );
      final start = DateTime.utc(2026);
      controller.updateLocation(now: start, isStationary: true);
      controller.updateLocation(
        now: start.add(const Duration(minutes: 1)),
        isStationary: true,
      );
      expect(controller.phase, InactivityPhase.prompted);
      controller.updateLocation(
        now: start.add(const Duration(minutes: 1, seconds: 1)),
        isStationary: false,
      );
      expect(controller.phase, InactivityPhase.idle);
      controller.updateLocation(
        now: start.add(const Duration(minutes: 2)),
        isStationary: true,
      );
      controller.confirmOk();
      expect(controller.phase, InactivityPhase.idle);
    });

    test('no response triggers escalation', () {
      final controller = InactivityController(
        stationaryThreshold: Duration.zero,
        promptTimeout: const Duration(minutes: 2),
      );
      final start = DateTime.utc(2026);
      controller.updateLocation(now: start, isStationary: true);
      expect(controller.phase, InactivityPhase.prompted);
      expect(
        controller.shouldEscalate(start.add(const Duration(minutes: 2))),
        isTrue,
      );
      expect(controller.phase, InactivityPhase.escalated);
    });
  });

  group('US 5.6 AMS risk', () {
    const advisor = AmsRiskAdvisor();

    test('normal and excessive ascent gain', () {
      expect(advisor.hasExcessiveDailyGain(500), isFalse);
      expect(advisor.hasExcessiveDailyGain(501), isTrue);
    });

    test('Lake Louise severity is classified', () {
      const mild = LakeLouiseScore(
        headache: 1,
        gastrointestinal: 0,
        fatigue: 1,
        dizziness: 0,
      );
      const moderate = LakeLouiseScore(
        headache: 2,
        gastrointestinal: 2,
        fatigue: 1,
        dizziness: 1,
      );
      const severe = LakeLouiseScore(
        headache: 3,
        gastrointestinal: 3,
        fatigue: 3,
        dizziness: 2,
      );
      expect(mild.severity, LlsSeverity.mild);
      expect(moderate.severity, LlsSeverity.moderate);
      expect(severe.severity, LlsSeverity.severe);
    });

    test('combined risk matrix activates high-risk warning', () {
      const moderate = LakeLouiseScore(
        headache: 2,
        gastrointestinal: 1,
        fatigue: 2,
        dizziness: 1,
      );
      final level = advisor.evaluate(
        score: moderate,
        dailyElevationGain: 800,
        currentAltitude: 3800,
      );
      expect(level, AmsRiskLevel.severe);
      expect(advisor.shouldShowWarning(level), isTrue);
    });
  });

  group('US 5.1 SOS countdown', () {
    test('cancel prevents confirmation', () {
      final countdown = SosCountdown(seconds: 3)..start();
      countdown.tick();
      countdown.cancel();
      countdown.tick();
      expect(countdown.state, SosCountdownState.cancelled);
    });

    test('zero seconds reaches confirmed after ticks', () {
      final countdown = SosCountdown(seconds: 2)..start();
      countdown.tick();
      countdown.tick();
      expect(countdown.state, SosCountdownState.confirmed);
    });
  });

  group('US 5.4 validation', () {
    test('past return is rejected and future return accepted', () {
      final now = DateTime.utc(2026, 1, 1);
      expect(
        CheckInValidator.validateExpectedReturn(
          now.subtract(const Duration(minutes: 1)),
          now,
        ),
        isNotNull,
      );
      expect(
        CheckInValidator.validateExpectedReturn(
          now.add(const Duration(minutes: 1)),
          now,
        ),
        isNull,
      );
    });

    test('zero emergency contacts is rejected', () {
      expect(CheckInValidator.validateEmergencyContacts(0), isNotNull);
      expect(CheckInValidator.validateEmergencyContacts(1), isNull);
    });
  });

  group('US 5.2 and US 5.7 Hive', () {
    late Directory temp;

    setUp(() async {
      temp = await Directory.systemTemp.createTemp('khojmarga_sprint5');
      Hive.init(temp.path);
    });

    tearDown(() async {
      await Hive.close();
      await temp.delete(recursive: true);
    });

    test('SOS alerts remain FIFO and status/retry persist', () async {
      final dataSource = PendingSosLocalDataSource();
      await dataSource.enqueue(
        PendingSosAlert(
          id: 'new',
          userId: 'u1',
          latitude: 27.7,
          longitude: 85.3,
          timestamp: DateTime.utc(2026, 1, 2),
        ),
      );
      await dataSource.enqueue(
        PendingSosAlert(
          id: 'old',
          userId: 'u1',
          latitude: 27.8,
          longitude: 85.4,
          timestamp: DateTime.utc(2026, 1, 1),
        ),
      );
      final pending = await dataSource.fetchPending();
      expect(pending.map((item) => item.id), ['old', 'new']);

      await dataSource.updateStatus(
        id: 'new',
        status: 'failed',
        retryIncrement: 5,
        maxRetries: 5,
      );
      final failed = (await dataSource.fetchPending(status: 'failed')).single;
      expect(failed.retryCount, 5);
      expect(failed.status, 'failed');

      await dataSource.delete('old');
      expect(await dataSource.fetchPending(), hasLength(0));
    });

    test('first aid bundles contain required offline entries', () async {
      final repository = FirstAidRepository();
      final guides = await repository.getGuides();
      expect(
        guides.map((guide) => guide.id),
        containsAll(['ams', 'hypothermia', 'frostbite', 'sprains']),
      );
      for (final guide in guides) {
        expect(guide.medicalDisclaimer, contains('medical care'));
        expect(guide.symptoms, isNotEmpty);
        expect(guide.immediateSteps, isNotEmpty);
        expect(guide.redFlags, isNotEmpty);
      }
      final cached = await repository.getGuides();
      expect(cached, hasLength(4));
    });
  });
}
