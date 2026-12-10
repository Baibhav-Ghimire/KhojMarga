import 'track_point.dart';

enum TrackingSessionState { idle, recording, paused, stopped }

abstract class TrackingValidators {
  static const double defaultMaximumGpsAccuracyMeters = 50;
  static const int minimumPolylineLength = 2;

  static String? validateCoordinates(double? latitude, double? longitude) {
    if (latitude == null ||
        !latitude.isFinite ||
        latitude < -90 ||
        latitude > 90) {
      return 'Latitude must be a finite value between -90 and 90.';
    }
    if (longitude == null ||
        !longitude.isFinite ||
        longitude < -180 ||
        longitude > 180) {
      return 'Longitude must be a finite value between -180 and 180.';
    }
    return null;
  }

  static bool hasValidCoordinates(double? latitude, double? longitude) =>
      validateCoordinates(latitude, longitude) == null;

  static String? validateGpsAccuracy(
    double? accuracyMeters, {
    double maximumAccuracyMeters = defaultMaximumGpsAccuracyMeters,
  }) {
    if (!maximumAccuracyMeters.isFinite || maximumAccuracyMeters < 0) {
      throw ArgumentError.value(
        maximumAccuracyMeters,
        'maximumAccuracyMeters',
        'Must be finite and non-negative.',
      );
    }
    if (accuracyMeters == null ||
        !accuracyMeters.isFinite ||
        accuracyMeters < 0) {
      return 'GPS accuracy must be a finite, non-negative value.';
    }
    if (accuracyMeters > maximumAccuracyMeters) {
      return 'GPS accuracy must be no greater than $maximumAccuracyMeters meters.';
    }
    return null;
  }

  static bool hasAcceptableGpsAccuracy(
    double? accuracyMeters, {
    double maximumAccuracyMeters = defaultMaximumGpsAccuracyMeters,
  }) =>
      validateGpsAccuracy(
        accuracyMeters,
        maximumAccuracyMeters: maximumAccuracyMeters,
      ) ==
      null;

  static String? validatePolyline(
    List<TrackPoint> polyline, {
    int minimumLength = minimumPolylineLength,
  }) {
    if (minimumLength < 1) {
      throw ArgumentError.value(
        minimumLength,
        'minimumLength',
        'Must be at least one.',
      );
    }
    if (polyline.length < minimumLength) {
      return 'Trail polyline must contain at least $minimumLength points.';
    }
    return null;
  }

  static String? validateCanStart(TrackingSessionState state) {
    if (state == TrackingSessionState.recording) {
      return 'A tracking session is already active.';
    }
    if (state == TrackingSessionState.paused) {
      return 'Resume the paused tracking session instead of starting another.';
    }
    return null;
  }

  static String? validateCanPause(TrackingSessionState state) {
    if (state != TrackingSessionState.recording) {
      return 'Only an active tracking session can be paused.';
    }
    return null;
  }

  static String? validateCanResume(TrackingSessionState state) {
    if (state != TrackingSessionState.paused) {
      return 'Only a paused tracking session can be resumed.';
    }
    return null;
  }

  static String? validateCanStop(TrackingSessionState state) {
    if (state != TrackingSessionState.recording &&
        state != TrackingSessionState.paused) {
      return 'There is no active tracking session to stop.';
    }
    return null;
  }
}
