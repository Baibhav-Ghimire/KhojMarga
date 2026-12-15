import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../first_aid_screen.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../providers/offline_safety_providers.dart';
import '../widgets/offline_map_view.dart';
import '../widgets/region_download_tile.dart';
import '../widgets/trail_risk_alert_banner.dart';
import '../widgets/weather_forecast_card.dart';

class OfflineSafetyDashboardScreen extends ConsumerStatefulWidget {
  const OfflineSafetyDashboardScreen({super.key});

  @override
  ConsumerState<OfflineSafetyDashboardScreen> createState() =>
      _OfflineSafetyDashboardScreenState();
}

class _OfflineSafetyDashboardScreenState
    extends ConsumerState<OfflineSafetyDashboardScreen> {

  WeatherRequestParams _getParamsForRegion(String regionId) {
    switch (regionId) {
      case 'everest-region':
        return const WeatherRequestParams(
          regionName: 'Everest Khumbu Region',
          latitude: 27.9881,
          longitude: 86.9250,
          altitudeMeters: 5364,
        );
      case 'langtang-region':
        return const WeatherRequestParams(
          regionName: 'Langtang Kyanjin Valley',
          latitude: 28.2112,
          longitude: 85.5681,
          altitudeMeters: 3870,
        );
      case 'manaslu-region':
        return const WeatherRequestParams(
          regionName: 'Manaslu Circuit Region',
          latitude: 28.5500,
          longitude: 84.6333,
          altitudeMeters: 5160,
        );
      case 'annapurna-region':
      default:
        return const WeatherRequestParams(
          regionName: 'Annapurna Sanctuary',
          latitude: 28.5300,
          longitude: 83.8783,
          altitudeMeters: 4130,
        );
    }
  }

  String _getTrekIdForRegion(String regionId) {
    switch (regionId) {
      case 'everest-region':
        return 'everest-base-camp';
      case 'langtang-region':
        return 'langtang-valley';
      case 'manaslu-region':
        return 'manaslu-circuit';
      case 'annapurna-region':
      default:
        return 'annapurna-base-camp';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeRegionId = ref.watch(activeRegionIdProvider);
    final weatherParams = _getParamsForRegion(activeRegionId);
    final trekId = _getTrekIdForRegion(activeRegionId);

    final regionsAsync = ref.watch(offlineRegionsProvider);
    final poisAsync = ref.watch(safetyPOIsProvider(activeRegionId));
    final trailAsync = ref.watch(trailGeometryProvider(trekId));
    final weatherAsync = ref.watch(regionWeatherProvider(weatherParams));
    final riskAsync = ref.watch(trailRiskAssessmentProvider(weatherParams));

    final downloadState = ref.watch(regionDownloadControllerProvider);
    final activePOIFilter = ref.watch(selectedPOITypeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Map & Trail Safety'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Weather Forecast',
            onPressed: () {
              ref.invalidate(regionWeatherProvider(weatherParams));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.medical_services_outlined),
                  ),
                  title: const Text('Offline first-aid guide'),
                  subtitle: const Text(
                    'Quick steps for altitude illness, cold injuries and sprains',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FirstAidScreen(),
                    ),
                  ),
                ),
              ),
            ),

            // 1. AI Safety Weather Trail-Risk Banner
            riskAsync.when(
              data: (riskAssessment) => TrailRiskAlertBanner(
                assessment: riskAssessment,
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(16.0),
                child: LoadingView(message: 'Evaluating trail risk hazards...'),
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsets.all(16.0),
                child: ErrorView(
                  message: 'Risk evaluation error: $err',
                  onRetry: () => ref.invalidate(regionWeatherProvider(weatherParams)),
                ),
              ),
            ),

            // Region Selector Dropdown Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.place_outlined, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Active Trek Region:',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.colorScheme.outlineVariant),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: activeRegionId,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(
                              value: 'annapurna-region',
                              child: Text('Annapurna Sanctuary'),
                            ),
                            DropdownMenuItem(
                              value: 'everest-region',
                              child: Text('Everest Khumbu Region'),
                            ),
                            DropdownMenuItem(
                              value: 'langtang-region',
                              child: Text('Langtang Kyanjin Valley'),
                            ),
                            DropdownMenuItem(
                              value: 'manaslu-region',
                              child: Text('Manaslu Circuit'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              ref.read(activeRegionIdProvider.notifier).state = val;
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Interactive Offline Map with Trails & Safety POIs
            trailAsync.when(
              data: (trail) {
                return poisAsync.when(
                  data: (pois) => OfflineMapView(
                    trail: trail,
                    pois: pois,
                    activeFilter: activePOIFilter,
                    onFilterChanged: (filter) {
                      ref.read(selectedPOITypeProvider.notifier).state = filter;
                    },
                  ),
                  loading: () => const SizedBox(
                    height: 280,
                    child: LoadingView(message: 'Loading safety POIs...'),
                  ),
                  error: (err, _) => ErrorView(message: 'Error loading POIs: $err'),
                );
              },
              loading: () => const SizedBox(
                height: 280,
                child: LoadingView(message: 'Loading offline trail polylines...'),
              ),
              error: (err, _) => ErrorView(message: 'Error loading trail map: $err'),
            ),

            // 3. Live Weather + 3-Day Forecast Card with Offline Cache
            weatherAsync.when(
              data: (forecast) => WeatherForecastCard(
                forecastResponse: forecast,
                onRefresh: () {
                  ref.invalidate(regionWeatherProvider(weatherParams));
                },
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(16.0),
                child: LoadingView(message: 'Fetching live weather forecast...'),
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsets.all(16.0),
                child: ErrorView(
                  message: 'Weather fetch error: $err',
                  onRetry: () => ref.invalidate(regionWeatherProvider(weatherParams)),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // 4. Offline Map Region Download Manager
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.download_for_offline, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Offline Map Region Manager',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),

            if (downloadState.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: theme.colorScheme.onErrorContainer),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          downloadState.error!,
                          style: TextStyle(color: theme.colorScheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            regionsAsync.when(
              data: (regions) {
                return Column(
                  children: regions.map((region) {
                    final activeRegion = downloadState.activeDownloads[region.id] ?? region;
                    return RegionDownloadTile(
                      region: activeRegion,
                      onDownload: () {
                        ref
                            .read(regionDownloadControllerProvider.notifier)
                            .downloadRegion(activeRegion);
                      },
                      onDelete: () {
                        ref
                            .read(regionDownloadControllerProvider.notifier)
                            .deleteRegion(activeRegion.id);
                      },
                    );
                  }).toList(),
                );
              },
              loading: () => const LoadingView(message: 'Loading region map list...'),
              error: (err, _) => ErrorView(message: 'Error loading regions: $err'),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
