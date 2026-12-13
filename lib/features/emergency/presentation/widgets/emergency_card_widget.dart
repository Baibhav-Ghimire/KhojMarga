import 'package:flutter/material.dart';
import '../../data/models/emergency_info_model.dart';
import '../../../../core/widgets/sync_status_badge.dart';

class EmergencyCardWidget extends StatelessWidget {
  final EmergencyInfo emergencyInfo;
  final VoidCallback onEditPressed;

  const EmergencyCardWidget({
    super.key,
    required this.emergencyInfo,
    required this.onEditPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.red.shade700,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.medical_services, color: Colors.white, size: 28),
                    SizedBox(width: 8),
                    Text(
                      'Medical Emergency ID',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SyncStatusBadge(
                  status: emergencyInfo.isSynced
                      ? SyncStatus.synced
                      : SyncStatus.pendingSync,
                ),
              ],
            ),
            const Divider(color: Colors.white38, height: 24),
            Row(
              children: [
                _buildInfoColumn('Blood Group', emergencyInfo.bloodGroup),
                const SizedBox(width: 24),
                _buildInfoColumn('Insurance No.', emergencyInfo.insuranceNumber.isEmpty ? 'None' : emergencyInfo.insuranceNumber),
              ],
            ),
            const SizedBox(height: 12),
            _buildListInfo('Allergies', emergencyInfo.allergies),
            const SizedBox(height: 8),
            _buildListInfo('Medications', emergencyInfo.medications),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: onEditPressed,
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Edit Info'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.red.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildListInfo(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 2),
        items.isEmpty
            ? const Text('None specified', style: TextStyle(color: Colors.white, fontStyle: FontStyle.italic))
            : Wrap(
                spacing: 6,
                runSpacing: 4,
                children: items.map((item) => Chip(
                  label: Text(item, style: const TextStyle(fontSize: 12)),
                  backgroundColor: Colors.white.withOpacity(0.9),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                )).toList(),
              ),
      ],
    );
  }
}
