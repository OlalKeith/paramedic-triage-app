import 'package:flutter/material.dart';

// Three states: offline, pending, synced. Offline takes priority over
// pending count - if there's no network, regardless of how many records are queued.
class SyncStatusBar extends StatelessWidget {
  final int pendingCount;
  final bool isOffline;

  const SyncStatusBar({super.key, required this.pendingCount, required this.isOffline});

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;
    final String label;

    if (isOffline) {
      color = Colors.red.shade700;
      icon = Icons.wifi_off;
      label = 'Offline - records saved locally';
    } else if (pendingCount > 0) {
      color = Colors.amber.shade800;
      icon = Icons.cloud_off;
      label = '$pendingCount record${pendingCount == 1 ? '' : 's'} pending sync';
    } else {
      color = Colors.green.shade700;
      icon = Icons.check_circle;
      label = 'All records synced';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      color: color.withOpacity(0.12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }
}