import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/data/mock_nepal.dart';
import 'package:khojmarga/features/tracking/data/in_memory_tracking_repository.dart';
import 'package:khojmarga/features/tracking/data/location_tracking_service.dart';
import 'package:khojmarga/features/tracking/presentation/providers/tracking_providers.dart';
import 'package:khojmarga/features/tracking/presentation/providers/tracking_ui_providers.dart';
import 'package:khojmarga/features/tracking/presentation/screens/track_session_detail_screen.dart';
import 'package:khojmarga/features/tracking/presentation/screens/tracking_screen.dart';

import '../../../helpers/tracking_test_helpers.dart';

/// Widget tests for the live tracking screen: US 3.1 (live recording),
/// US 3.2 (background tracking), US 3.4 (ETA) and US 3.5 (off-route alert).
void main() {
  late FakeLocationTrackingService service;
  late InMemoryTrackingRepository repository;
  late PlatformChannelRecorder platform;

  Future<void> pumpScreen(
    WidgetTester tester, {
    List<Override> extra = const [],
  }) async {
    useTallScreen(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationTrackingServiceProvider.overrideWithValue(service),
          trackingRepositoryProvider.overrideWithValue(repository),
          ...extra,
        ],
        child: const MaterialApp(home: TrackingScreen()),
      ),
    );
    await tester.pump();
  }

  Future<void> startFreeRecording(WidgetTester tester) async {
    await tester.tap(find.text('Start tracking'));
    await tester.pumpAndSettle();
  }

  Future<void> selectTrek(WidgetTester tester, String title) async {
    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title).last);
    await tester.pumpAndSettle();
  }

  setUp(() {
    service = FakeLocationTrackingService();
    repository = InMemoryTrackingRepository();
    platform = PlatformChannelRecorder();
  });

  Future<void> installPlatform(WidgetTester tester) async {
    platform.install();
    addTearDown(platform.uninstall);
  }

  group('idle state', () {
    testWidgets('offers to start, lets the user pick a trek, explains '
        'background tracking (US 3.2)', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Trek tracker'), findsOneWidget);
      expect(find.text('Ready to record'), findsOneWidget);
      expect(find.text('Start tracking'), findsOneWidget);
      expect(find.text('Which trek are you on?'), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String?>), findsOneWidget);
      expect(find.text('Keeps recording in the background'), findsOneWidget);
      // Nothing is recording yet.
      expect(find.text('Pause'), findsNothing);
      expect(find.text('Finish'), findsNothing);
    });

    testWidgets('has a Track history shortcut', (tester) async {
      await pumpScreen(tester);
      expect(find.byTooltip('Track history'), findsOneWidget);
    });
  });

  group('starting (US 3.1)', () {
    testWidgets('Start tracking switches to the recording view', (
      tester,
    ) async {
      await installPlatform(tester);
      await pumpScreen(tester);

      await startFreeRecording(tester);

      expect(service.isTracking, isTrue);
      expect(find.text('Recording'), findsOneWidget);
      expect(find.text('Waiting for a GPS fix…'), findsOneWidget);
      expect(find.text('Pause'), findsOneWidget);
      expect(find.text('Finish'), findsOneWidget);
      expect(find.text('Start tracking'), findsNothing);
    });

    testWidgets('shows a permission error with an App settings action', (
      tester,
    ) async {
      await installPlatform(tester);
      service.startError = const LocationTrackingException(
        'Location permission is unavailable. Grant location access in app settings.',
      );
      await pumpScreen(tester);

      await tester.tap(find.text('Start tracking'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text(
          'Location permission is unavailable. Grant location access in app settings.',
        ),
        findsOneWidget,
      );
      expect(find.text('App settings'), findsOneWidget);
      // Still idle, so the user can retry.
      expect(find.text('Start tracking'), findsOneWidget);
      expect(find.text('Recording'), findsNothing);
    });

    testWidgets('offers Location settings when GPS is switched off', (
      tester,
    ) async {
      await installPlatform(tester);
      service.startError = const LocationTrackingException(
        'Location services are disabled. Enable location to start tracking.',
      );
      await pumpScreen(tester);

      await tester.tap(find.text('Start tracking'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Location settings'), findsOneWidget);
    });
  });

  group('live metrics (US 3.1)', () {
    testWidgets('distance, elevation, time, speed and pace update from GPS '
        'points', (tester) async {
      await installPlatform(tester);
      await pumpScreen(tester);
      await startFreeRecording(tester);

      for (var i = 0; i < 3; i++) {
        service.emit(walkPoint(i));
      }
      await tester.pumpAndSettle();

      expect(find.text('222 m'), findsOneWidget); // distance
      expect(find.text('20 m'), findsOneWidget); // elevation gain
      expect(find.text('0 m'), findsOneWidget); // elevation loss
      expect(find.text('2:00'), findsOneWidget); // elapsed
      expect(find.text('6.7 km/h'), findsOneWidget); // current speed
      expect(find.text('9:00 /km'), findsOneWidget); // average pace
      expect(find.text('3 GPS points'), findsOneWidget);
      expect(find.text('Waiting for a GPS fix…'), findsNothing);
    });

    testWidgets('a GPS stream error is surfaced as a banner', (tester) async {
      await installPlatform(tester);
      await pumpScreen(tester);
      await startFreeRecording(tester);

      service.controller.addError(
        const LocationTrackingException('GPS signal lost'),
      );
      await tester.pumpAndSettle();

      expect(find.text('GPS problem'), findsOneWidget);
      expect(find.text('GPS signal lost'), findsOneWidget);
    });
  });

  group('pause and resume', () {
    testWidgets('Pause becomes Resume and back', (tester) async {
      await installPlatform(tester);
      await pumpScreen(tester);
      await startFreeRecording(tester);

      await tester.tap(find.text('Pause'));
      await tester.pumpAndSettle();
      expect(service.isPaused, isTrue);
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);

      await tester.tap(find.text('Resume'));
      await tester.pumpAndSettle();
      expect(service.isPaused, isFalse);
      expect(find.text('Recording'), findsOneWidget);
      expect(find.text('Pause'), findsOneWidget);
    });
  });

  group('ETA and off-route alert (US 3.4 / 3.5)', () {
    final trek = MockNepalData.treks.first;

    Override trailOverride() => trekTrailProvider.overrideWith(
      (ref, trekId) async => PlannedTrail(
        trekId: trekId,
        polyline: meridianTrail(),
        elevationGainMeters: 300,
        elevationLossMeters: 50,
      ),
    );

    testWidgets('without a trek there is no ETA', (tester) async {
      await installPlatform(tester);
      await pumpScreen(tester);
      await startFreeRecording(tester);
      service.emit(walkPoint(0));
      service.emit(walkPoint(1));
      await tester.pumpAndSettle();

      expect(find.text('Estimated arrival'), findsOneWidget);
      expect(find.text('Select a trek for ETA'), findsOneWidget);
      expect(find.text('You may be off the trail'), findsNothing);
    });

    testWidgets('with a trek: shows an ETA and stays quiet while on the '
        'trail', (tester) async {
      await installPlatform(tester);
      await pumpScreen(tester, extra: [trailOverride()]);
      await selectTrek(tester, trek.title);
      expect(
        find.text("ETA and off-route alerts will use this trek's trail."),
        findsOneWidget,
      );
      await startFreeRecording(tester);

      service.emit(walkPoint(0));
      service.emit(walkPoint(1));
      await tester.pumpAndSettle();

      expect(find.text('Select a trek for ETA'), findsNothing);
      expect(find.text('Estimated arrival'), findsOneWidget);
      expect(find.text('You may be off the trail'), findsNothing);
      expect(platform.hapticCount, 0);
    });

    testWidgets('leaving the trail raises the alert once, with a haptic, and '
        'clears when back on the trail', (tester) async {
      await installPlatform(tester);
      await pumpScreen(tester, extra: [trailOverride()]);
      await selectTrek(tester, trek.title);
      await startFreeRecording(tester);

      service.emit(walkPoint(0));
      service.emit(walkPoint(1));
      await tester.pumpAndSettle();
      expect(find.text('You may be off the trail'), findsNothing);

      service.emit(farOffTrailPoint(2));
      await tester.pumpAndSettle();
      expect(find.text('You may be off the trail'), findsOneWidget);
      expect(platform.hapticCount, 1);

      // Still off-trail: no repeated buzzing.
      service.emit(farOffTrailPoint(3));
      await tester.pumpAndSettle();
      expect(find.text('You may be off the trail'), findsOneWidget);
      expect(platform.hapticCount, 1);

      // Back on the trail: alert disappears.
      service.emit(walkPoint(4));
      await tester.pumpAndSettle();
      expect(find.text('You may be off the trail'), findsNothing);
    });

    testWidgets('a trek with no route data still records, and says so', (
      tester,
    ) async {
      await installPlatform(tester);
      await pumpScreen(
        tester,
        extra: [trekTrailProvider.overrideWith((ref, trekId) async => null)],
      );
      await selectTrek(tester, trek.title);

      await tester.tap(find.text('Start tracking'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text(
          'No route data for this trek yet, so ETA and off-route alerts are off. Recording continues.',
        ),
        findsOneWidget,
      );
      expect(service.isTracking, isTrue);
      expect(find.text('Recording'), findsOneWidget);
    });
  });

  group('finishing (US 3.3 save)', () {
    testWidgets('asks for confirmation and can be cancelled', (tester) async {
      await installPlatform(tester);
      await pumpScreen(tester);
      await startFreeRecording(tester);

      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(find.text('Finish this trek?'), findsOneWidget);

      await tester.tap(find.text('Keep recording'));
      await tester.pumpAndSettle();
      expect(find.text('Finish this trek?'), findsNothing);
      expect(service.isTracking, isTrue);
      expect(await repository.getUserTrackHistory('guest'), isEmpty);
    });

    testWidgets('saves the session and opens its summary', (tester) async {
      await installPlatform(tester);
      await pumpScreen(tester);
      await startFreeRecording(tester);
      for (var i = 0; i < 3; i++) {
        service.emit(walkPoint(i));
      }
      await tester.pumpAndSettle();

      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish & save'));
      await tester.pumpAndSettle();

      final saved = await repository.getUserTrackHistory('guest');
      expect(saved.length, 1);
      expect(saved.single.points.length, 3);
      expect(saved.single.metrics.distanceMeters, greaterThan(200));
      expect(service.isTracking, isFalse);
      // The detail screen for the new session is on top.
      expect(find.byType(TrackSessionDetailScreen), findsOneWidget);
      expect(find.text('Copy GPX route'), findsOneWidget);
    });

    testWidgets('finishing with no GPS points saves nothing and explains '
        'why', (tester) async {
      await installPlatform(tester);
      await pumpScreen(tester);
      await startFreeRecording(tester);

      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish & save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text('No GPS points were recorded, so nothing was saved.'),
        findsOneWidget,
      );
      expect(await repository.getUserTrackHistory('guest'), isEmpty);
      expect(find.byType(TrackSessionDetailScreen), findsNothing);
    });
  });
}
