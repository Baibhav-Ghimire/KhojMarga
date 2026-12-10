import 'package:flutter/material.dart';
import '../../domain/models/trail_risk_assessment.dart';

class TrailRiskAlertBanner extends StatelessWidget {
  final TrailRiskAssessment assessment;
  final VoidCallback? onTapDetails;

  const TrailRiskAlertBanner({
    super.key,
    required this.assessment,
    this.onTapDetails,
  });

  Color _getBgColor(ThemeData theme) {
    switch (assessment.overallLevel) {
      case TrailRiskLevel.low:
        return Colors.green.shade50;
      case TrailRiskLevel.moderate:
        return Colors.amber.shade50;
      case TrailRiskLevel.high:
        return Colors.orange.shade50;
      case TrailRiskLevel.severe:
        return Colors.red.shade50;
    }
  }

  Color _getBorderColor(ThemeData theme) {
    switch (assessment.overallLevel) {
      case TrailRiskLevel.low:
        return Colors.green.shade400;
      case TrailRiskLevel.moderate:
        return Colors.amber.shade600;
      case TrailRiskLevel.high:
        return Colors.orange.shade600;
      case TrailRiskLevel.severe:
        return Colors.red.shade700;
    }
  }

  Color _getTextColor(ThemeData theme) {
    switch (assessment.overallLevel) {
      case TrailRiskLevel.low:
        return Colors.green.shade900;
      case TrailRiskLevel.moderate:
        return Colors.amber.shade900;
      case TrailRiskLevel.high:
        return Colors.orange.shade900;
      case TrailRiskLevel.severe:
        return Colors.red.shade900;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = _getBgColor(theme);
    final borderColor = _getBorderColor(theme);
    final textColor = _getTextColor(theme);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: 1.5),
      ),
      child: InkWell(
        onTap: onTapDetails ?? () => _showRiskDetailsDialog(context),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    assessment.overallLevel.icon,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              assessment.overallLevel.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: assessment.isCachedData
                                    ? Colors.grey.shade300
                                    : Colors.blue.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    assessment.isCachedData
                                        ? Icons.offline_pin_outlined
                                        : Icons.wifi,
                                    size: 12,
                                    color: assessment.isCachedData
                                        ? Colors.grey.shade800
                                        : Colors.blue.shade900,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    assessment.isCachedData ? 'Cached' : 'Live Risk',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: assessment.isCachedData
                                          ? Colors.grey.shade800
                                          : Colors.blue.shade900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${assessment.altitudeMeters}m Altitude • ${assessment.weather.condition} (${assessment.weather.tempCelsius}°C)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: textColor.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                assessment.overallLevel.summary,
                style: theme.textTheme.bodyMedium?.copyWith(color: textColor),
              ),
              if (assessment.activeTriggers.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),
                Text(
                  'Active Hazards (${assessment.activeTriggers.length}):',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: assessment.activeTriggers.map((trigger) {
                    return Chip(
                      avatar: Text(trigger.type.icon, style: const TextStyle(fontSize: 14)),
                      label: Text(trigger.title, style: const TextStyle(fontSize: 12)),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: Colors.white.withValues(alpha: 0.8),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showRiskDetailsDialog(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _RiskDetailsModal(assessment: assessment),
    );
  }
}

class _RiskDetailsModal extends StatelessWidget {
  final TrailRiskAssessment assessment;

  const _RiskDetailsModal({required this.assessment});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              Text(assessment.overallLevel.icon, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Safety Risk Assessment',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Altitude: ${assessment.altitudeMeters}m • ${assessment.weather.formattedAge}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          if (assessment.activeTriggers.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.check_circle_outline, color: Colors.green, size: 48),
                    SizedBox(height: 8),
                    Text('No severe weather hazard triggers active.'),
                    Text('Standard mountain precautions apply.', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                itemCount: assessment.activeTriggers.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final trigger = assessment.activeTriggers[index];
                  return Card(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(trigger.type.icon, style: const TextStyle(fontSize: 20)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  trigger.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(trigger.description, style: theme.textTheme.bodySmall),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.privacy_tip_outlined, size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Action: ${trigger.recommendation}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
