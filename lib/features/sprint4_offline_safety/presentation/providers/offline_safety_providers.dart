import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/offline_map_repository.dart';
import '../../data/repositories/weather_repository.dart';
import '../../domain/models/offline_region.dart';
import '../../domain/models/safety_poi.dart';
import '../../domain/models/trail_geometry.dart';
import '../../domain/models/trail_risk_assessment.dart';
import '../../domain/models/weather_info.dart';
import '../../domain/services/trail_risk_engine.dart';

// Repositories
final offlineMapRepositoryProvider = Provider<OfflineMapRepository>((ref) {
  return DefaultOfflineMapRepository();
});

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return DefaultWeatherRepository();
});

// Selected Region & POI Filter State
final activeRegionIdProvider = StateProvider<String>((ref) => 'annapurna-region');

final selectedPOITypeProvider = StateProvider<SafetyPOIType?>((ref) => null);

// Offline Regions List Provider
final offlineRegionsProvider = FutureProvider<List<OfflineRegion>>((ref) async {
  final repo = ref.watch(offlineMapRepositoryProvider);
  return repo.getOfflineRegions();
});

// Safety POIs Provider
final safetyPOIsProvider = FutureProvider.family<List<SafetyPOI>, String>((ref, regionId) async {
  final repo = ref.watch(offlineMapRepositoryProvider);
  final filterType = ref.watch(selectedPOITypeProvider);
  return repo.getPOIsForRegion(regionId, filterType: filterType);
});

// Trail Geometry Provider
final trailGeometryProvider = FutureProvider.family<TrailGeometry, String>((ref, trekId) async {
  final repo = ref.watch(offlineMapRepositoryProvider);
  final regionId = ref.watch(activeRegionIdProvider);
  return repo.getTrailGeometry(trekId, regionId);
});

// Weather Request Parameters Class
class WeatherRequestParams {
  final String regionName;
  final double latitude;
  final double longitude;
  final int altitudeMeters;
  final bool forceRefresh;

  const WeatherRequestParams({
    required this.regionName,
    required this.latitude,
    required this.longitude,
    this.altitudeMeters = 3500,
    this.forceRefresh = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeatherRequestParams &&
          runtimeType == other.runtimeType &&
          regionName == other.regionName &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          altitudeMeters == other.altitudeMeters &&
          forceRefresh == other.forceRefresh;

  @override
  int get hashCode =>
      regionName.hashCode ^
      latitude.hashCode ^
      longitude.hashCode ^
      altitudeMeters.hashCode ^
      forceRefresh.hashCode;
}

// Weather Forecast Provider
final regionWeatherProvider =
    FutureProvider.family<WeatherForecastResponse, WeatherRequestParams>((ref, params) async {
  final repo = ref.watch(weatherRepositoryProvider);
  return repo.getWeatherForRegion(
    regionName: params.regionName,
    latitude: params.latitude,
    longitude: params.longitude,
    altitudeMeters: params.altitudeMeters,
    forceRefresh: params.forceRefresh,
  );
});

// Trail Risk Assessment Provider
final trailRiskAssessmentProvider =
    Provider.family<AsyncValue<TrailRiskAssessment>, WeatherRequestParams>((ref, params) {
  final weatherAsync = ref.watch(regionWeatherProvider(params));

  return weatherAsync.whenData((weatherResponse) {
    return TrailRiskEngine.evaluateRisk(
      weather: weatherResponse.current,
      altitudeMeters: params.altitudeMeters,
    );
  });
});

// Region Download Manager Controller
class RegionDownloadState {
  final Map<String, OfflineRegion> activeDownloads;
  final String? error;

  const RegionDownloadState({
    this.activeDownloads = const {},
    this.error,
  });

  RegionDownloadState copyWith({
    Map<String, OfflineRegion>? activeDownloads,
    String? error,
    bool clearError = false,
  }) {
    return RegionDownloadState(
      activeDownloads: activeDownloads ?? this.activeDownloads,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class RegionDownloadNotifier extends StateNotifier<RegionDownloadState> {
  final OfflineMapRepository _repository;

  RegionDownloadNotifier(this._repository) : super(const RegionDownloadState());

  Future<void> downloadRegion(OfflineRegion region, {double availableStorageMb = 500.0}) async {
    try {
      final updatedMap = Map<String, OfflineRegion>.from(state.activeDownloads);
      updatedMap[region.id] = region.copyWith(isDownloading: true, clearError: true);
      state = state.copyWith(activeDownloads: updatedMap, clearError: true);

      final stream = _repository.downloadRegion(region, availableStorageMb);

      await for (final updatedRegion in stream) {
        final currentMap = Map<String, OfflineRegion>.from(state.activeDownloads);
        currentMap[region.id] = updatedRegion;
        state = state.copyWith(activeDownloads: currentMap);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> deleteRegion(String regionId) async {
    try {
      await _repository.deleteRegion(regionId);
      final currentMap = Map<String, OfflineRegion>.from(state.activeDownloads);
      currentMap.remove(regionId);
      state = state.copyWith(activeDownloads: currentMap, clearError: true);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final regionDownloadControllerProvider =
    StateNotifierProvider<RegionDownloadNotifier, RegionDownloadState>((ref) {
  final repo = ref.watch(offlineMapRepositoryProvider);
  return RegionDownloadNotifier(repo);
});
