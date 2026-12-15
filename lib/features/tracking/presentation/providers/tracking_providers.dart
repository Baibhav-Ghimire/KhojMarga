import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/gpx_serializer.dart';
import '../../data/local_tracking_repository.dart';
import '../../data/location_tracking_service.dart';
import '../../domain/off_route_detector.dart';
import '../../domain/pace_eta_predictor.dart';
import '../../domain/track_metrics_calculator.dart';
import '../../domain/track_point.dart';
import '../../domain/track_session.dart';
import '../../domain/tracking_metrics.dart';
import '../../domain/tracking_repository.dart';
import '../../domain/tracking_validators.dart';

final locationTrackingServiceProvider = Provider<LocationTrackingService>((
  ref,
) {
  final service = LocationTrackingService();
  ref.onDispose(() {
    unawaited(service.dispose());
  });
  return service;
});

final trackingRepositoryProvider = Provider<TrackingRepository>((ref) {
  // Persisted on the device so track history survives an app restart.
  return LocalTrackingRepository(getApplicationDocumentsDirectory);
});

final trackMetricsCalculatorProvider = Provider<TrackMetricsCalculator>((ref) {
  return TrackMetricsCalculator();
});

final paceEtaPredictorProvider = Provider<PaceEtaPredictor>((ref) {
  return const PaceEtaPredictor();
});

final offRouteDetectorProvider = Provider<OffRouteDetector>((ref) {
  return OffRouteDetector();
});

class TrackingState {
  final bool isTracking;
  final bool isPaused;
  final List<TrackPoint> points;
  final TrackingMetrics metrics;
  final DateTime? eta;
  final bool? offRouteStatus;
  final String? errorMessage;

  TrackingState({
    this.isTracking = false,
    this.isPaused = false,
    List<TrackPoint> points = const [],
    this.metrics = TrackingMetrics.zero,
    this.eta,
    this.offRouteStatus,
    this.errorMessage,
  }) : points = List.unmodifiable(points);

  TrackingState copyWith({
    bool? isTracking,
    bool? isPaused,
    List<TrackPoint>? points,
    TrackingMetrics? metrics,
    DateTime? eta,
    bool clearEta = false,
    bool? offRouteStatus,
    bool clearOffRouteStatus = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TrackingState(
      isTracking: isTracking ?? this.isTracking,
      isPaused: isPaused ?? this.isPaused,
      points: points ?? this.points,
      metrics: metrics ?? this.metrics,
      eta: clearEta ? null : (eta ?? this.eta),
      offRouteStatus: clearOffRouteStatus
          ? null
          : (offRouteStatus ?? this.offRouteStatus),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class TrackingNotifier extends StateNotifier<TrackingState> {
  final LocationTrackingService _locationService;
  final TrackMetricsCalculator _metricsCalculator;
  final PaceEtaPredictor _paceEtaPredictor;
  final OffRouteDetector _offRouteDetector;
  final TrackingRepository _repository;

  StreamSubscription<TrackPoint>? _pointSubscription;
  List<TrackPoint> _trailPolyline = const [];
  String? _userId;
  String? _trekId;
  String _sessionName = 'Recorded trek';
  double _remainingElevationGainMeters = 0;
  double _remainingElevationLossMeters = 0;
  double _userSpeedCorrectionFactor = 1;

  TrackingNotifier({
    required LocationTrackingService locationService,
    required TrackMetricsCalculator metricsCalculator,
    required PaceEtaPredictor paceEtaPredictor,
    required OffRouteDetector offRouteDetector,
    required TrackingRepository repository,
  }) : this._(
         locationService,
         metricsCalculator,
         paceEtaPredictor,
         offRouteDetector,
         repository,
       );

  TrackingNotifier._(
    this._locationService,
    this._metricsCalculator,
    this._paceEtaPredictor,
    this._offRouteDetector,
    this._repository,
  ) : super(TrackingState());

  Future<void> startTracking({
    required String userId,
    String? trekId,
    String name = 'Recorded trek',
    List<TrackPoint> trailPolyline = const [],
    double remainingElevationGainMeters = 0,
    double remainingElevationLossMeters = 0,
    double userSpeedCorrectionFactor = 1,
  }) async {
    final sessionValidation = TrackingValidators.validateCanStart(
      _locationService.isPaused
          ? TrackingSessionState.paused
          : (_locationService.isTracking
                ? TrackingSessionState.recording
                : TrackingSessionState.idle),
    );
    if (sessionValidation != null) {
      throw LocationTrackingException(sessionValidation);
    }
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'Must not be empty.');
    }
    if (!remainingElevationGainMeters.isFinite ||
        remainingElevationGainMeters < 0) {
      throw ArgumentError.value(
        remainingElevationGainMeters,
        'remainingElevationGainMeters',
        'Must be finite and non-negative.',
      );
    }
    if (!remainingElevationLossMeters.isFinite ||
        remainingElevationLossMeters < 0) {
      throw ArgumentError.value(
        remainingElevationLossMeters,
        'remainingElevationLossMeters',
        'Must be finite and non-negative.',
      );
    }
    if (!userSpeedCorrectionFactor.isFinite || userSpeedCorrectionFactor <= 0) {
      throw ArgumentError.value(
        userSpeedCorrectionFactor,
        'userSpeedCorrectionFactor',
        'Must be finite and greater than zero.',
      );
    }

    _userId = userId;
    _trekId = trekId;
    _sessionName = name;
    _trailPolyline = List.unmodifiable(trailPolyline);
    _remainingElevationGainMeters = remainingElevationGainMeters;
    _remainingElevationLossMeters = remainingElevationLossMeters;
    _userSpeedCorrectionFactor = userSpeedCorrectionFactor.clamp(0.5, 2.0);
    _metricsCalculator.reset();

    state = TrackingState(isTracking: true);
    try {
      _pointSubscription = _locationService.trackPoints.listen(
        _onTrackPoint,
        onError: (Object error, StackTrace stackTrace) {
          state = state.copyWith(
            errorMessage: error.toString(),
            clearEta: true,
          );
        },
      );
      await _locationService.startTracking();
    } catch (error) {
      await _pointSubscription?.cancel();
      _pointSubscription = null;
      state = TrackingState(errorMessage: error.toString());
      rethrow;
    }
  }

  Future<void> pauseTracking() async {
    final validation = TrackingValidators.validateCanPause(
      state.isPaused
          ? TrackingSessionState.paused
          : (state.isTracking
                ? TrackingSessionState.recording
                : TrackingSessionState.idle),
    );
    if (validation != null) throw LocationTrackingException(validation);
    await _locationService.pauseTracking();
    state = state.copyWith(isPaused: true, clearError: true);
  }

  Future<void> resumeTracking() async {
    final validation = TrackingValidators.validateCanResume(
      state.isPaused
          ? TrackingSessionState.paused
          : (state.isTracking
                ? TrackingSessionState.recording
                : TrackingSessionState.idle),
    );
    if (validation != null) throw LocationTrackingException(validation);
    await _locationService.resumeTracking();
    state = state.copyWith(isPaused: false, clearError: true);
  }

  Future<TrackSession?> stopTracking() async {
    final sessionStatus = state.isPaused
        ? TrackingSessionState.paused
        : (state.isTracking
              ? TrackingSessionState.recording
              : TrackingSessionState.idle);
    final validation = TrackingValidators.validateCanStop(sessionStatus);
    if (validation != null) throw LocationTrackingException(validation);

    await _locationService.stopTracking();
    await _pointSubscription?.cancel();
    _pointSubscription = null;
    final userId = _userId!;
    final endedAt = DateTime.now();
    TrackSession? session;

    if (state.points.isNotEmpty) {
      final sessionId = _newSessionId();
      final sessionData = TrackSession(
        id: sessionId,
        userId: userId,
        trekId: _trekId,
        name: _sessionName,
        startedAt: state.points.first.timestamp,
        endedAt: endedAt,
        metrics: state.metrics,
        points: state.points,
      );
      session = TrackSession(
        id: sessionId,
        userId: userId,
        trekId: _trekId,
        name: _sessionName,
        startedAt: state.points.first.timestamp,
        endedAt: endedAt,
        metrics: state.metrics,
        points: state.points,
        gpxData: const GpxSerializer().toGpx(sessionData),
      );
    }

    state = state.copyWith(
      isTracking: false,
      isPaused: false,
      clearEta: true,
      clearError: true,
    );
    _userId = null;
    _trekId = null;
    if (session != null) {
      try {
        await _repository.saveTrackSession(session);
      } catch (error) {
        state = state.copyWith(errorMessage: error.toString());
        rethrow;
      }
    }
    return session;
  }

  Future<void> disposeTracking() async {
    await _locationService.stopTracking();
    await _pointSubscription?.cancel();
    _pointSubscription = null;
  }

  void _onTrackPoint(TrackPoint point) {
    final points = [...state.points, point];
    final metrics = _metricsCalculator.addPoint(point);
    final distanceToTrail = _offRouteDetector.distanceToPolylineMeters(
      point: point,
      polyline: _trailPolyline,
    );
    DateTime? eta;
    if (_trailPolyline.length >= 2) {
      final routeDistance = TrackMetricsCalculator()
          .calculate(_trailPolyline)
          .distanceMeters;
      final remainingDistance = max(
        0.0,
        routeDistance - metrics.distanceMeters,
      );
      eta = _paceEtaPredictor
          .predict(
            remainingDistanceMeters: remainingDistance,
            elevationGainMeters: _remainingElevationGainMeters,
            elevationLossMeters: _remainingElevationLossMeters,
            userSpeedCorrectionFactor: _userSpeedCorrectionFactor,
            from: point.timestamp,
          )
          .eta;
    }

    state = state.copyWith(
      points: points,
      metrics: metrics,
      eta: eta,
      clearEta: eta == null,
      offRouteStatus: distanceToTrail == null
          ? null
          : distanceToTrail > _offRouteDetector.thresholdMeters,
      clearOffRouteStatus: distanceToTrail == null,
      clearError: true,
    );
  }

  String _newSessionId() {
    final randomSuffix = Random.secure().nextInt(1 << 32);
    return '${DateTime.now().microsecondsSinceEpoch}-$randomSuffix';
  }
}

final trackingNotifierProvider =
    StateNotifierProvider.autoDispose<TrackingNotifier, TrackingState>((ref) {
      final service = ref.watch(locationTrackingServiceProvider);
      final notifier = TrackingNotifier(
        locationService: service,
        metricsCalculator: ref.watch(trackMetricsCalculatorProvider),
        paceEtaPredictor: ref.watch(paceEtaPredictorProvider),
        offRouteDetector: ref.watch(offRouteDetectorProvider),
        repository: ref.watch(trackingRepositoryProvider),
      );
      ref.onDispose(() {
        unawaited(notifier.disposeTracking());
      });
      return notifier;
    });
