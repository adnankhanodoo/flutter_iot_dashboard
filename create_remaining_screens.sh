#!/bin/bash

# Dashboard Screen
cat > lib/screens/dashboard_screen.dart << 'EOFDASH'
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/device_provider.dart';
import '../providers/alert_provider.dart';
import '../providers/site_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          context.read<DeviceProvider>().fetchDevices(),
          context.read<AlertProvider>().fetchAlerts(),
          context.read<SiteProvider>().fetchSites(),
        ]);
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Overview',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Consumer3<DeviceProvider, AlertProvider, SiteProvider>(
              builder: (context, deviceProv, alertProv, siteProv, child) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _StatCard(
                          title: 'Total Devices',
                          value: '${deviceProv.totalDevices}',
                          icon: Icons.devices,
                          color: Colors.blue,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _StatCard(
                          title: 'Online',
                          value: '${deviceProv.onlineDevices}',
                          icon: Icons.check_circle,
                          color: Colors.green,
                        )),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _StatCard(
                          title: 'Offline',
                          value: '${deviceProv.offlineDevices}',
                          icon: Icons.cancel,
                          color: Colors.red,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _StatCard(
                          title: 'Active Alerts',
                          value: '${alertProv.newAlerts + alertProv.inProgressAlerts}',
                          icon: Icons.warning,
                          color: Colors.orange,
                        )),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _StatCard(
                          title: 'Total Sites',
                          value: '${siteProv.sites.length}',
                          icon: Icons.location_city,
                          color: Colors.purple,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _StatCard(
                          title: 'Total Rooms',
                          value: '${siteProv.rooms.length}',
                          icon: Icons.meeting_room,
                          color: Colors.teal,
                        )),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
EOFDASH

# Devices Screen
cat > lib/screens/devices_screen.dart << 'EOFDEV'
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/device_provider.dart';
import '../models/device.dart';
import 'device_detail_screen.dart';

class DevicesScreen extends StatelessWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DeviceProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.devices.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: provider.selectedFilter == 'all',
                    onSelected: (_) => provider.setFilter('all'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Online'),
                    selected: provider.selectedFilter == 'online',
                    onSelected: (_) => provider.setFilter('online'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Offline'),
                    selected: provider.selectedFilter == 'offline',
                    onSelected: (_) => provider.setFilter('offline'),
                  ),
                ],
              ),
            ),
            // Device list
            Expanded(
              child: RefreshIndicator(
                onRefresh: provider.fetchDevices,
                child: ListView.builder(
                  itemCount: provider.devices.length,
                  itemBuilder: (context, index) {
                    final device = provider.devices[index];
                    return DeviceListTile(device: device);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class DeviceListTile extends StatelessWidget {
  final Device device;

  const DeviceListTile({super.key, required this.device});

  Color _getStatusColor() {
    switch (device.status.toLowerCase()) {
      case 'online': return Colors.green;
      case 'offline': return Colors.red;
      case 'error': return Colors.orange;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor().withOpacity(0.2),
          child: Icon(
            Icons.sensors,
            color: _getStatusColor(),
          ),
        ),
        title: Text(
          device.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${device.deviceType} • ${device.siteName ?? 'Unknown Site'}'),
            if (device.roomName != null) Text('Room: ${device.roomName}'),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                device.status,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            if (device.hasAlerts)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${device.activeAlerts}',
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DeviceDetailScreen(deviceId: device.id),
            ),
          );
        },
      ),
    );
  }
}
EOFDEV

# Alerts Screen  
cat > lib/screens/alerts_screen.dart << 'EOFALERT'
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
EOFALERT

# Sites Screen
cat > lib/screens/sites_screen.dart << 'EOFSITE'
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/site_provider.dart';

class SitesScreen extends StatelessWidget {
  const SitesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SiteProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.sites.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: provider.fetchSites,
          child: ListView.builder(
            itemCount: provider.sites.length,
            itemBuilder: (context, index) {
              final site = provider.sites[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ExpansionTile(
                  leading: const Icon(Icons.location_city, color: Colors.purple),
                  title: Text(site.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(site.address ?? 'No address'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${site.deviceCount} devices'),
                      if (site.activeAlerts > 0)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${site.activeAlerts}',
                            style: const TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                    ],
                  ),
                  children: [
                    ListTile(
                      title: Text('Rooms: ${site.roomCount}'),
                      subtitle: Text('Devices: ${site.deviceCount}'),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
EOFSITE

# Device Detail Screen
cat > lib/screens/device_detail_screen.dart << 'EOFDETAIL'
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/device_provider.dart';

class DeviceDetailScreen extends StatelessWidget {
  final int deviceId;

  const DeviceDetailScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context) {
    final device = context.read<DeviceProvider>().getDeviceById(deviceId);

    if (device == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Device Not Found')),
        body: const Center(child: Text('Device not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(device.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await context.read<DeviceProvider>().refreshDeviceStatus(deviceId);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Status refreshed')),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard('Device Information', [
              _InfoRow('Name', device.name),
              _InfoRow('ID', device.deviceId),
              _InfoRow('Type', device.deviceType),
              _InfoRow('Status', device.status),
            ]),
            const SizedBox(height: 16),
            _buildInfoCard('Location', [
              _InfoRow('Site', device.siteName ?? 'N/A'),
              _InfoRow('Room', device.roomName ?? 'N/A'),
            ]),
            const SizedBox(height: 16),
            if (device.manufacturer != null || device.model != null)
              _buildInfoCard('Hardware', [
                if (device.manufacturer != null) _InfoRow('Manufacturer', device.manufacturer!),
                if (device.model != null) _InfoRow('Model', device.model!),
                if (device.serialNumber != null) _InfoRow('Serial', device.serialNumber!),
              ]),
            const SizedBox(height: 16),
            if (device.canControl)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Device Control', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () async {
                              await context.read<DeviceProvider>().controlDevice(deviceId, true);
                            },
                            icon: const Icon(Icons.power_settings_new),
                            label: const Text('Turn ON'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          ),
                          ElevatedButton.icon(
                            onPressed: () async {
                              await context.read<DeviceProvider>().controlDevice(deviceId, false);
                            },
                            icon: const Icon(Icons.power_off),
                            label: const Text('Turn OFF'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            ...children,
          ],
        ),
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
            width: 100,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
EOFDETAIL

# Alert Detail Screen
cat > lib/screens/alert_detail_screen.dart << 'EOFALERTDET'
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
EOFALERTDET

echo "All screens created successfully!"
