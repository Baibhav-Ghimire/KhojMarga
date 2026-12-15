import 'package:flutter/material.dart';

class EmergencyStatusBanner extends StatelessWidget {
  final bool isSynced;
  final VoidCallback? onSyncTap;

  const EmergencyStatusBanner({
    super.key,
    required this.isSynced,
    this.onSyncTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: isSynced ? Colors.green.shade50 : Colors.orange.shade50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                isSynced ? Icons.cloud_done : Icons.cloud_sync,
                color: isSynced ? Colors.green : Colors.orange,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isSynced ? 'Synced with Cloud' : 'Offline / Pending Sync',
                style: TextStyle(
                  color: isSynced ? Colors.green.shade800 : Colors.orange.shade800,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          if (!isSynced && onSyncTap != null)
            TextButton.icon(
              onPressed: onSyncTap,
              icon: const Icon(Icons.sync, size: 14),
              label: const Text('Sync Now', style: TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }
}
