import 'package:flutter/material.dart';
import '../../domain/models/offline_region.dart';

class RegionDownloadTile extends StatelessWidget {
  final OfflineRegion region;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  const RegionDownloadTile({
    super.key,
    required this.region,
    required this.onDownload,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  region.isDownloaded
                      ? Icons.offline_pin
                      : (region.isDownloading ? Icons.downloading : Icons.download_for_offline_outlined),
                  color: region.isDownloaded
                      ? Colors.green.shade700
                      : (region.isDownloading ? theme.colorScheme.primary : theme.colorScheme.outline),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        region.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        region.isDownloaded
                            ? 'Downloaded (${region.estimatedSizeMb.toStringAsFixed(1)} MB)'
                            : (region.isDownloading
                                ? 'Downloading... ${(region.progress * 100).toStringAsFixed(0)}%'
                                : 'Est. size: ${region.estimatedSizeMb.toStringAsFixed(1)} MB'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: region.isDownloaded ? Colors.green.shade700 : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (region.isDownloading)
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                else if (region.isDownloaded)
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                    tooltip: 'Delete offline region map',
                    onPressed: onDelete,
                  )
                else
                  FilledButton.tonalIcon(
                    onPressed: onDownload,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(64, 48),
                    ),
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Download'),
                  ),
              ],
            ),
            if (region.isDownloading) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(value: region.progress),
            ],
            if (region.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                region.errorMessage!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
