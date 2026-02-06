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
