import 'package:flutter/material.dart';

enum SyncStatus { synced, pendingSync, offline }

class SyncStatusBadge extends StatelessWidget {
  final SyncStatus status;

  const SyncStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;
    IconData icon;

    switch (status) {
      case SyncStatus.synced:
        color = Colors.green;
        text = 'Synced';
        icon = Icons.cloud_done;
        break;
      case SyncStatus.pendingSync:
        color = Colors.orange;
        text = 'Pending Sync';
        icon = Icons.cloud_upload;
        break;
      case SyncStatus.offline:
        color = Colors.grey;
        text = 'Offline';
        icon = Icons.cloud_off;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
