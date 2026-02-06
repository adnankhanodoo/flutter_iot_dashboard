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
