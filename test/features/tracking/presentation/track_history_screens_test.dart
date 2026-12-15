import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/tracking/data/location_tracking_service.dart';
import 'package:khojmarga/features/tracking/domain/track_session.dart';
import 'package:khojmarga/features/tracking/presentation/providers/tracking_providers.dart';
import 'package:khojmarga/features/tracking/presentation/screens/track_history_screen.dart';
import 'package:khojmarga/features/tracking/presentation/screens/track_session_detail_screen.dart';
import 'package:khojmarga/features/tracking/presentation/screens/tracking_screen.dart';
import 'package:khojmarga/features/tracking/presentation/widgets/tracker_entry_card.dart';

import '../../../helpers/tracking_test_helpers.dart';

/// Widget tests for US 3.3 (track history), the session summary, and the
/// Plan-tab entry card.
void main() {
  late ControllableTrackingRepository repository;
  late PlatformChannelRecorder platform;

  Future<void> pumpHistory(WidgetTester tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [trackingRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: TrackHistoryScreen()),
      ),
    );
  }

  setUp(() {
    repository = ControllableTrackingRepository();
    platform = PlatformChannelRecorder();
  });

  group('TrackHistoryScreen', () {
    testWidgets('shows a loading indicator, then the list', (tester) async {
      repository.loadGate = Completer<void>();
      await repository.saveTrackSession(makeSession(id: 'a', name: 'Poon Hill'));
      await pumpHistory(tester);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      repository.loadGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Poon Hill'), findsOneWidget);
    });

    testWidgets('empty state when nothing has been recorded', (tester) async {
      await pumpHistory(tester);
      await tester.pumpAndSettle();

      expect(find.text('No recorded treks yet'), findsOneWidget);
    });

    testWidgets('lists the user\'s treks newest first with their stats', (
      tester,
    ) async {
      await repository.saveTrackSession(
        makeSession(
          id: 'old',
          name: 'Older walk',
          startedAt: DateTime(2026, 12, 1, 6),
        ),
      );
      await repository.saveTrackSession(
        makeSession(
          id: 'new',
          name: 'Newer walk',
          startedAt: DateTime(2026, 12, 10, 6),
          distanceMeters: 12345,
        ),
      );
      // Another user's trek must never appear.
      await repository.saveTrackSession(
        makeSession(id: 'x', name: 'Someone else', userId: 'other-user'),
      );
      await pumpHistory(tester);
      await tester.pumpAndSettle();

      expect(find.text('Newer walk'), findsOneWidget);
      expect(find.text('Older walk'), findsOneWidget);
      expect(find.text('Someone else'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Newer walk')).dy,
        lessThan(tester.getTopLeft(find.text('Older walk')).dy),
      );
      expect(find.textContaining('12.35 km'), findsOneWidget);
      expect(find.textContaining('10 Dec 2026'), findsOneWidget);
      expect(find.textContaining('▲ 800 m'), findsNWidgets(2));
    });

    testWidgets('error state offers Try again, which recovers', (
      tester,
    ) async {
      repository.failLoad = true;
      await repository.saveTrackSession(makeSession(id: 'a', name: 'Poon Hill'));
      await pumpHistory(tester);
      await tester.pumpAndSettle();

      expect(find.text("We couldn't load your recorded treks."), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      repository.failLoad = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Poon Hill'), findsOneWidget);
    });

    testWidgets('delete asks first; Cancel keeps the trek', (tester) async {
      await repository.saveTrackSession(makeSession(id: 'a', name: 'Poon Hill'));
      await pumpHistory(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Delete trek'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this trek?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Poon Hill'), findsOneWidget);
      expect(await repository.getUserTrackHistory('guest'), hasLength(1));
    });

    testWidgets('confirming delete removes it and shows the empty state', (
      tester,
    ) async {
      await repository.saveTrackSession(makeSession(id: 'a', name: 'Poon Hill'));
      await pumpHistory(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Delete trek'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(await repository.getUserTrackHistory('guest'), isEmpty);
      expect(find.text('No recorded treks yet'), findsOneWidget);
    });

    testWidgets('a failed delete keeps the trek and tells the user', (
      tester,
    ) async {
      repository.failDelete = true;
      await repository.saveTrackSession(makeSession(id: 'a', name: 'Poon Hill'));
      await pumpHistory(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Delete trek'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining("Couldn't delete"), findsOneWidget);
      expect(find.text('Poon Hill'), findsOneWidget);
    });

    testWidgets('tapping a trek opens its summary', (tester) async {
      await repository.saveTrackSession(makeSession(id: 'a', name: 'Poon Hill'));
      await pumpHistory(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Poon Hill'));
      await tester.pumpAndSettle();

      expect(find.byType(TrackSessionDetailScreen), findsOneWidget);
      expect(find.text('Copy GPX route'), findsOneWidget);
    });
  });

  group('TrackSessionDetailScreen', () {
    Future<void> pumpDetail(WidgetTester tester, TrackSession session) async {
      useTallScreen(tester);
      platform.install();
      addTearDown(platform.uninstall);
      await tester.pumpWidget(
        MaterialApp(home: TrackSessionDetailScreen(session: session)),
      );
    }

    testWidgets('shows the stored metrics', (tester) async {
      await pumpDetail(tester, makeSession(id: 'a', name: 'Poon Hill'));

      expect(find.text('Poon Hill'), findsOneWidget); // app bar title
      expect(find.text('5.00 km'), findsOneWidget);
      expect(find.text('2:05:00'), findsOneWidget);
      expect(find.text('800 m'), findsOneWidget);
      expect(find.text('300 m'), findsOneWidget);
    });

    testWidgets('draws a route preview when there are enough points', (
      tester,
    ) async {
      await pumpDetail(tester, makeSession(id: 'a'));

      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is RoutePreviewPainter,
        ),
        findsOneWidget,
      );
      expect(find.text('Not enough GPS points to draw a route.'), findsNothing);
    });

    testWidgets('explains when there are too few points to draw', (
      tester,
    ) async {
      await pumpDetail(
        tester,
        makeSession(id: 'a', points: [walkPoint(0)]),
      );

      expect(
        find.text('Not enough GPS points to draw a route.'),
        findsOneWidget,
      );
    });

    testWidgets('Copy GPX puts valid GPX on the clipboard', (tester) async {
      await pumpDetail(tester, makeSession(id: 'a', name: 'Poon Hill'));

      await tester.tap(find.text('Copy GPX route'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(platform.clipboardText, contains('<gpx'));
      expect(platform.clipboardText, contains('<trkpt'));
      expect(platform.clipboardText, contains('Poon Hill'));
      expect(find.text('GPX copied to clipboard.'), findsOneWidget);
    });

    testWidgets('prefers the GPX already stored on the session', (
      tester,
    ) async {
      await pumpDetail(
        tester,
        makeSession(id: 'a', gpxData: '<gpx>stored</gpx>'),
      );

      await tester.tap(find.text('Copy GPX route'));
      await tester.pump();

      expect(platform.clipboardText, '<gpx>stored</gpx>');
    });
  });

  group('TrackerEntryCard (Plan tab)', () {
    late FakeLocationTrackingService service;

    Future<void> pumpCard(WidgetTester tester) async {
      useTallScreen(tester);
      service = FakeLocationTrackingService();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            locationTrackingServiceProvider.overrideWithValue(service),
            trackingRepositoryProvider.overrideWithValue(repository),
          ],
          child: const MaterialApp(home: Scaffold(body: TrackerEntryCard())),
        ),
      );
    }

    testWidgets('invites the user to record when idle', (tester) async {
      await pumpCard(tester);

      expect(find.text('Record a trek'), findsOneWidget);
      expect(find.textContaining('off-route alerts'), findsOneWidget);
    });

    testWidgets('opens the tracker when tapped', (tester) async {
      await pumpCard(tester);

      await tester.tap(find.text('Record a trek'));
      await tester.pumpAndSettle();

      expect(find.byType(TrackingScreen), findsOneWidget);
      expect(find.text('Trek tracker'), findsOneWidget);
    });

    testWidgets('reflects a live recording, then a pause', (tester) async {
      await pumpCard(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(TrackerEntryCard)),
      );
      final notifier = container.read(trackingNotifierProvider.notifier);

      await notifier.startTracking(userId: 'guest');
      await tester.pump();
      expect(find.text('Recording in progress'), findsOneWidget);

      await notifier.pauseTracking();
      await tester.pump();
      expect(find.text('Recording paused'), findsOneWidget);
    });
  });
}
