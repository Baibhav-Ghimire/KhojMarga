import 'package:flutter/material.dart';

import '../models/trek_model.dart';
import '../theme/app_theme.dart';

class TrekCard extends StatelessWidget {
  final Trek trek;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  const TrekCard({
    super.key,
    required this.trek,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSave,
  });

  Color _difficultyBg(TrekDifficulty d) {
    switch (d) {
      case TrekDifficulty.easy:
        return AppColors.successContainer;
      case TrekDifficulty.moderate:
        return AppColors.warningContainer;
      case TrekDifficulty.challenging:
        return AppColors.secondaryContainer;
    }
  }

  Color _difficultyFg(TrekDifficulty d) {
    switch (d) {
      case TrekDifficulty.easy:
        return AppColors.success;
      case TrekDifficulty.moderate:
        return AppColors.warning;
      case TrekDifficulty.challenging:
        return AppColors.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 16:9 Hero Image with Frosted Region Pill & Save Toggle
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    trek.imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        color: AppColors.surfaceVariant,
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: AppColors.primaryContainer,
                      child: const Center(
                        child: Icon(
                          Icons.terrain_rounded,
                          size: 48,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  // Subtle bottom gradient for polish
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.18),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.28),
                        ],
                      ),
                    ),
                  ),
                  // Top-left Region Pill
                  Positioned(
                    top: AppSpacing.md,
                    left: AppSpacing.md,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.58),
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${trek.region} Region',
                            style: textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Top-right Circular Save Button (48x48 touch target)
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: Semantics(
                      label: isSaved
                          ? 'Remove ${trek.title} from saved treks'
                          : 'Save ${trek.title}',
                      button: true,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.92),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onToggleSave,
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Icon(
                              isSaved
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isSaved
                                  ? AppColors.secondary
                                  : AppColors.textPrimary,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Card Body
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          trek.title,
                          style: textTheme.titleMedium?.copyWith(fontSize: 18),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _difficultyBg(trek.difficulty),
                          borderRadius: BorderRadius.circular(AppRadius.chip),
                        ),
                        child: Text(
                          trek.difficulty.label,
                          style: textTheme.labelSmall?.copyWith(
                            color: _difficultyFg(trek.difficulty),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Divider(height: 1, color: AppColors.outlineVariant),
                  const SizedBox(height: AppSpacing.md),
                  // Bottom Metadata Row: Duration, Max Altitude, Best Season
                  Wrap(
                    spacing: AppSpacing.lg,
                    runSpacing: AppSpacing.xs,
                    children: [
                      _MetaItem(
                        icon: Icons.schedule_rounded,
                        text: '${trek.durationDays} days',
                        isMono: true,
                      ),
                      _MetaItem(
                        icon: Icons.landscape_rounded,
                        text: trek.formattedAltitude,
                        isMono: true,
                      ),
                      _MetaItem(
                        icon: Icons.wb_sunny_outlined,
                        text: trek.primarySeasonsLabel,
                        isMono: false,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isMono;

  const _MetaItem({
    required this.icon,
    required this.text,
    required this.isMono,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 5),
        Text(
          text,
          style: isMono
              ? AppTheme.monoStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          )
              : textTheme.labelMedium?.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}