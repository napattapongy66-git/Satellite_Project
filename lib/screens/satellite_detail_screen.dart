import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/satellite_provider.dart';
import '../models/satellite_model.dart';
import 'satellite_add_update_screen.dart';

class SatelliteDetailScreen extends StatelessWidget {
  static const routeName = '/satellite-detail';
  const SatelliteDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)!.settings.arguments as String;
    final s = context.select<SatelliteProvider, Satellite?>((p) => p.items.firstWhere((e) => e.id == id));
    final hasImg = (s!.imageUrl.trim().isNotEmpty);

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final pad = w < 600 ? 16.0 : 20.0;
        final bannerH = w < 600 ? 200.0 : 240.0;

        return Scaffold(
          appBar: AppBar(
            title: Text(s.name),
            actions: [
              IconButton(onPressed: () => Navigator.pushNamed(context, SatelliteAddUpdateScreen.routeName, arguments: s.id), icon: const Icon(Icons.edit_outlined)),
              IconButton(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Delete'),
                      content: Text('Delete "${s.name}"?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(_, false), child: const Text('Cancel')),
                        FilledButton(onPressed: () => Navigator.pop(_, true), child: const Text('Delete')),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await context.read<SatelliteProvider>().remove(s.id);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: EdgeInsets.all(pad),
            children: [
              Container(
                height: bannerH,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: hasImg ? null : const LinearGradient(colors: [Color(0xFF6C8CFF), Color(0xFF8E6CFF)]),
                ),
                child: hasImg
                    ? Image.network(s.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image)))
                    : const Center(child: Icon(Icons.satellite_alt, size: 96, color: Colors.white)),
              ),
              const SizedBox(height: 16),
              _tile('NORAD', s.noradId),
              _tile('Operator', s.operatorName),
              _tile('Orbit', s.orbitType),
              _tile('Status', s.status),
              _tile('Launched', DateFormat.yMMMMd().format(s.launchDate)),
              const SizedBox(height: 8),
              Text('Description', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(s.description),
            ],
          ),
        );
      },
    );
  }

  Widget _tile(String k, String v) {
    return Card(child: ListTile(title: Text(k), subtitle: Text(v)));
  }
}
