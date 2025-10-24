import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/satellite_provider.dart';
import 'satellite_add_update_screen.dart';

class SatelliteProfileScreen extends StatelessWidget {
  static const routeName = '/profile';
  const SatelliteProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<SatelliteProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(colors: [Color(0xFF6C8CFF), Color(0xFF8E6CFF)]),
            ),
            child: Row(
              children: [
                const CircleAvatar(radius: 34, child: Icon(Icons.person)),
                const SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [Text('Space Cadet', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white)), SizedBox(height: 6), Text('Exploring orbits and telemetry', style: TextStyle(color: Colors.white70))])),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.satellite_alt),
              title: const Text('Satellite Overview'),
              subtitle: Text('Total ${p.items.length} objects'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, '/dashboard'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Add Satellite'),
              onTap: () => Navigator.pushNamed(context, SatelliteAddUpdateScreen.routeName),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('About'),
              subtitle: const Text('Satellite app with Provider + SQLite'),
            ),
          ),
        ],
      ),
    );
  }
}
