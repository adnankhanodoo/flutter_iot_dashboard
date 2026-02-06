import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/alert_provider.dart';
import '../models/alert.dart';
import 'alert_detail_screen.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AlertProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.alerts.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: provider.fetchAlerts,
          child: ListView.builder(
            itemCount: provider.alerts.length,
            itemBuilder: (context, index) {
              final alert = provider.alerts[index];
              return AlertListTile(alert: alert);
            },
          ),
        );
      },
    );
  }
}

class AlertListTile extends StatelessWidget {
  final Alert alert;

  const AlertListTile({super.key, required this.alert});

  Color _getPriorityColor() {
    switch (alert.priority) {
      case '3': return Colors.red;
      case '2': return Colors.orange;
      case '1': return Colors.blue;
      default: return Colors.grey;
    }
  }

  IconData _getAlertIcon() {
    if (alert.isCritical) return Icons.error;
    if (alert.isError) return Icons.warning;
    if (alert.isWarning) return Icons.info;
    return Icons.notifications;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: Icon(_getAlertIcon(), color: _getPriorityColor(), size: 32),
        title: Text(alert.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(alert.deviceName ?? 'Unknown Device'),
            Text(
              'Detected: ${_formatDate(alert.detectedAt)}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: Chip(
          label: Text(
            alert.state,
            style: const TextStyle(fontSize: 11),
          ),
          backgroundColor: alert.isNew ? Colors.orange : Colors.blue,
          labelStyle: const TextStyle(color: Colors.white),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AlertDetailScreen(alertId: alert.id),
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
