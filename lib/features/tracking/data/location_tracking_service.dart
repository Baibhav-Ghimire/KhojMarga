import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/track_point.dart';
import '../domain/tracking_validators.dart';

class LocationTrackingException implements Exception {
  final String message;

  const LocationTrackingException(this.message);

  @override
  String toString() => message;
}

class LocationTrackingService {
  final double maximumAccuracyMeters;
  final Duration updateInterval;
  final int distanceFilterMeters;

  StreamController<TrackPoint>? _controller;
  StreamSubscription<Position>? _positionSubscription;
  bool _isTracking = false;
  bool _isPaused = false;

  LocationTrackingService({
    this.maximumAccuracyMeters =
        TrackingValidators.defaultMaximumGpsAccuracyMeters,
    this.updateInterval = const Duration(seconds: 3),
    this.distanceFilterMeters = 0,
  }) {
    if (!maximumAccuracyMeters.isFinite || maximumAccuracyMeters < 0) {
      throw ArgumentError.value(
        maximumAccuracyMeters,
        'maximumAccuracyMeters',
        'Must be finite and non-negative.',
      );
    }
    if (updateInterval <= Duration.zero) {
      throw ArgumentError.value(
        updateInterval,
        'updateInterval',
        'Must be greater than zero.',
      );
    }
    if (distanceFilterMeters < 0) {
      throw ArgumentError.value(
        distanceFilterMeters,
        'distanceFilterMeters',
        'Must be non-negative.',
      );
    }
  }

  bool get isTracking => _isTracking;
  bool get isPaused => _isPaused;
  Stream<TrackPoint> get trackPoints =>
      (_controller ??= StreamController<TrackPoint>.broadcast()).stream;

  Future<void> validateReadiness({bool requestPermission = true}) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationTrackingException(
        'Location services are disabled. Enable location to start tracking.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && requestPermission) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw const LocationTrackingException(
        'Location permission is unavailable. Grant location access in app settings.',
      );
    }
  }

  Future<Stream<TrackPoint>> startTracking() async {
    if (_isTracking) {
      throw const LocationTrackingException(
        'A tracking session is already active.',
      );
    }
    await validateReadiness();
    _controller ??= StreamController<TrackPoint>.broadcast();
    _isTracking = true;
    _isPaused = false;
    try {
      await _subscribeToPositions();
    } catch (_) {
      _isTracking = false;
      _isPaused = false;
      rethrow;
    }
    return _controller!.stream;
  }

  Future<void> pauseTracking() async {
    if (!_isTracking || _isPaused) {
      throw const LocationTrackingException(
        'Only an active tracking session can be paused.',
      );
    }
    _isPaused = true;
    await _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  Future<void> resumeTracking() async {
    if (!_isTracking || !_isPaused) {
      throw const LocationTrackingException(
        'Only a paused tracking session can be resumed.',
      );
    }
    await validateReadiness();
    _isPaused = false;
    try {
      await _subscribeToPositions();
    } catch (_) {
      _isPaused = true;
      rethrow;
    }
  }

  Future<void> stopTracking() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    _isTracking = false;
    _isPaused = false;
  }

  Future<void> dispose() async {
    await stopTracking();
    await _controller?.close();
    _controller = null;
  }

  Future<void> _subscribeToPositions() async {
    final controller = _controller!;
    final settings = defaultTargetPlatform == TargetPlatform.android
        ? AndroidSettings(
            accuracy: LocationAccuracy.bestForNavigation,
            distanceFilter: distanceFilterMeters,
            intervalDuration: updateInterval,
            foregroundNotificationConfig: const ForegroundNotificationConfig(
              notificationTitle: 'KhojMarga trek tracking',
              notificationText: 'Your route is being recorded.',
              notificationChannelName: 'Trek tracking',
              enableWakeLock: true,
              setOngoing: true,
            ),
          )
        : LocationSettings(
            accuracy: LocationAccuracy.bestForNavigation,
            distanceFilter: distanceFilterMeters,
          );

    _positionSubscription =
        Geolocator.getPositionStream(locationSettings: settings).listen(
          (position) {
            if (!TrackingValidators.hasValidCoordinates(
                  position.latitude,
                  position.longitude,
                ) ||
                !TrackingValidators.hasAcceptableGpsAccuracy(
                  position.accuracy,
                  maximumAccuracyMeters: maximumAccuracyMeters,
                )) {
              return;
            }

            controller.add(
              TrackPoint(
                latitude: position.latitude,
                longitude: position.longitude,
                elevationMeters: position.altitude.isFinite
                    ? position.altitude
                    : null,
                timestamp: position.timestamp,
                horizontalAccuracyMeters: position.accuracy,
              ),
            );
          },
          onError: (Object error, StackTrace stackTrace) {
            controller.addError(error, stackTrace);
          },
          cancelOnError: false,
        );
  }
}
