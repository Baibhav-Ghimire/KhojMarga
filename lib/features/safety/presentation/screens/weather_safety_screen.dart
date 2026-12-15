import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../weather/presentation/providers/weather_provider.dart';
import '../providers/trail_risk_provider.dart';
import '../../data/models/risk_rule_model.dart';

class WeatherSafetyScreen extends ConsumerWidget {
  const WeatherSafetyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherState = ref.watch(weatherProvider);
    final alertsState = ref.watch(trailRiskProvider);
    final riskRules = RiskRuleModel.defaultRules();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather & Trail Safety'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(weatherProvider.notifier).fetchWeather();
              ref.read(trailRiskProvider.notifier).loadAlerts();
            },
            tooltip: 'Refresh Weather & Alerts',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(weatherProvider.notifier).fetchWeather();
          await ref.read(trailRiskProvider.notifier).loadAlerts();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              weatherState.when(
                data: (weather) => Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              weather.locationName,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Chip(
                              label: Text(weather.condition),
                              backgroundColor: Colors.blue[50],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${weather.temperature.toStringAsFixed(1)}°C',
                              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Humidity: ${weather.humidity}%'),
                                Text('Wind: ${weather.windSpeed} km/h'),
                                Text('Visibility: ${weather.visibility} km'),
                              ],
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        const Text('3-Day Forecast', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: weather.forecast.map((f) {
                            return Column(
                              children: [
                                Text(f.day, style: const TextStyle(fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text('${f.tempMax}° / ${f.tempMin}°', style: const TextStyle(fontSize: 12)),
                                Text(f.condition, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, st) => Card(
                  color: Colors.red[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Failed to load weather: $err'),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Active Trail Risk Alerts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              alertsState.when(
                data: (alerts) => alerts.isEmpty
                    ? const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No active trail risk alerts. Safe to proceed.'),
                        ),
                      )
                    : Column(
                        children: alerts.map((alert) {
                          Color badgeColor = Colors.orange;
                          if (alert.severity == 'extreme') badgeColor = Colors.red;
                          if (alert.severity == 'low') badgeColor = Colors.green;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: badgeColor,
                                child: const Icon(Icons.warning_amber, color: Colors.white),
                              ),
                              title: Text(alert.alertTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(alert.regionName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  Text(alert.advice),
                                ],
                              ),
                              isThreeLine: true,
                            ),
                          );
                        }).toList(),
                      ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, st) => Text('Error loading alerts: $err'),
              ),
              const SizedBox(height: 24),
              const Text(
                'Safety Risk Rules',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...riskRules.map((rule) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.rule, color: Colors.teal),
                    title: Text('${rule.triggerType.toUpperCase()} (Threshold: ${rule.threshold})'),
                    subtitle: Text(rule.description),
                    trailing: Chip(
                      label: Text(rule.severity),
                      backgroundColor: Colors.amber[100],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
