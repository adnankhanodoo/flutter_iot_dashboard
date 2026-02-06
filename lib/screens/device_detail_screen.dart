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
