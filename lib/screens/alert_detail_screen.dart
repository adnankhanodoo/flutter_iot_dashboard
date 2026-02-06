import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/alert_provider.dart';

class AlertDetailScreen extends StatelessWidget {
  final int alertId;

  const AlertDetailScreen({super.key, required this.alertId});

  @override
  Widget build(BuildContext context) {
    final alert = context.read<AlertProvider>().getAlertById(alertId);

    if (alert == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Alert Not Found')),
        body: const Center(child: Text('Alert not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Alert Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(alert.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow('Type', alert.alertType),
                    _InfoRow('Priority', _getPriorityText(alert.priority)),
                    _InfoRow('State', alert.state),
                    _InfoRow('Device', alert.deviceName ?? 'N/A'),
                    _InfoRow('Site', alert.siteName ?? 'N/A'),
                    _InfoRow('Detected At', alert.detectedAt.toString()),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (alert.isNew)
              ElevatedButton.icon(
                onPressed: () async {
                  await context.read<AlertProvider>().acknowledgeAlert(alertId);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Alert acknowledged')),
                    );
                    Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.check),
                label: const Text('Acknowledge'),
              ),
            if (alert.isInProgress)
              ElevatedButton.icon(
                onPressed: () => _showResolveDialog(context),
                icon: const Icon(Icons.done),
                label: const Text('Resolve'),
              ),
          ],
        ),
      ),
    );
  }

  String _getPriorityText(String priority) {
    switch (priority) {
      case '3': return 'Very High';
      case '2': return 'High';
      case '1': return 'Normal';
      default: return 'Low';
    }
  }

  void _showResolveDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resolve Alert'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Resolution Notes',
            hintText: 'Describe how you resolved this issue',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await context.read<AlertProvider>().resolveAlert(alertId, controller.text);
                if (context.mounted) {
                  Navigator.pop(context);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Alert resolved')),
                  );
                }
              }
            },
            child: const Text('Resolve'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
