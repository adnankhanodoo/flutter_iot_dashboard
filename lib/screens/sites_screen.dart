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
