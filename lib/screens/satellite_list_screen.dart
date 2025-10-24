import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/satellite_provider.dart';
import 'satellite_add_update_screen.dart';
import 'satellite_detail_screen.dart';

class SatelliteListScreen extends StatelessWidget {
  static const routeName = '/satellites';
  const SatelliteListScreen({super.key});

  Future<void> _confirmAndDelete(BuildContext context, String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete'),
        content: Text('Delete "$name"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(_, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(_, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await context.read<SatelliteProvider>().remove(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<SatelliteProvider>();
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final isPhone = w < 600;
        final pad = isPhone ? 12.0 : 16.0;

        return Scaffold(
          appBar: AppBar(title: const Text('Satellites')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.pushNamed(context, SatelliteAddUpdateScreen.routeName),
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
          body: ListView.builder(
            padding: EdgeInsets.symmetric(vertical: 8, horizontal: pad),
            itemCount: p.items.length,
            itemBuilder: (_, i) {
              final s = p.items[i];
              final hasImg = s.imageUrl.trim().isNotEmpty;
              return Card(
                child: ListTile(
                  leading: hasImg
                      ? CircleAvatar(backgroundImage: NetworkImage(s.imageUrl))
                      : const CircleAvatar(child: Icon(Icons.satellite_alt)),
                  title: Text(s.name),
                  subtitle: Text('NORAD ${s.noradId} • ${s.orbitType} • ${s.status} • ${DateFormat.yMMMd().format(s.launchDate)}'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) async {
                      if (v == 'edit') {
                        Navigator.pushNamed(context, SatelliteAddUpdateScreen.routeName, arguments: s.id);
                      } else if (v == 'delete') {
                        await _confirmAndDelete(context, s.id, s.name);
                      } else if (v == 'view') {
                        Navigator.pushNamed(context, SatelliteDetailScreen.routeName, arguments: s.id);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'view', child: Text('View')),
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                  onTap: () => Navigator.pushNamed(context, SatelliteDetailScreen.routeName, arguments: s.id),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
