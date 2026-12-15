import 'dart:async';
import '../../domain/models/offline_region.dart';
import '../../domain/validators/offline_safety_validators.dart';

class MapboxDownloadService {
  static const String defaultAccessToken = String.fromEnvironment(
    'MAPBOX_ACCESS_TOKEN',
    defaultValue: 'pk.mapbox_demo_token_khojmarga_nepal_sprint4',
  );

  final String accessToken;
  final Map<String, StreamController<OfflineRegion>> _downloadProgressControllers = {};

  MapboxDownloadService({String? token})
      : accessToken = token ?? defaultAccessToken;

  /// Validates storage and initiates simulated Mapbox offline tile package download for a region
  Future<Stream<OfflineRegion>> startRegionDownload({
    required OfflineRegion region,
    required double availableStorageMb,
  }) async {
    final validationError = OfflineSafetyValidators.validateRegionDownload(
      bounds: region.bounds,
      estimatedSizeMb: region.estimatedSizeMb,
      availableStorageMb: availableStorageMb,
      isAlreadyDownloaded: region.isDownloaded,
    );

    if (validationError != null) {
      throw Exception(validationError);
    }

    _downloadProgressControllers[region.id]?.close();
    final controller = StreamController<OfflineRegion>.broadcast();
    _downloadProgressControllers[region.id] = controller;

    // Simulate progressive Mapbox tile downloading & tile pack creation
    _simulateDownloadProcess(region, controller);

    return controller.stream;
  }

  void _simulateDownloadProcess(
    OfflineRegion region,
    StreamController<OfflineRegion> controller,
  ) async {
    OfflineRegion current = region.copyWith(
      isDownloading: true,
      isDownloaded: false,
      progress: 0.05,
      downloadedSizeMb: 0.1,
      clearError: true,
    );
    controller.add(current);

    for (int step = 1; step <= 10; step++) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (controller.isClosed) return;

      final progress = (step * 0.1).clamp(0.0, 1.0);
      final downloadedMb = double.parse((region.estimatedSizeMb * progress).toStringAsFixed(1));

      current = current.copyWith(
        progress: progress,
        downloadedSizeMb: downloadedMb,
        isDownloading: progress < 1.0,
        isDownloaded: progress >= 1.0,
        downloadedAt: progress >= 1.0 ? DateTime.now() : null,
        lastUpdated: DateTime.now(),
      );

      controller.add(current);
    }

    controller.close();
    _downloadProgressControllers.remove(region.id);
  }

  void cancelDownload(String regionId) {
    _downloadProgressControllers[regionId]?.close();
    _downloadProgressControllers.remove(regionId);
  }
}
