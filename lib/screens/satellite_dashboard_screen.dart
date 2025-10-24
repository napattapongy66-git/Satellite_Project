import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/satellite_provider.dart';
import 'satellite_detail_screen.dart';
import 'satellite_add_update_screen.dart';

class SatelliteDashboardScreen extends StatelessWidget {
  static const routeName = '/dashboard';
  const SatelliteDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<SatelliteProvider>();
    final status = p.statusCount();
    final orbit = p.orbitCount();
    final recent = p.items.take(8).toList();

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final isPhone = w < 600;
        final cross = isPhone ? 2 : 4;
        final pad = isPhone ? 12.0 : 16.0;
        final bannerH = isPhone ? 104.0 : 136.0;

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: bannerH,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: EdgeInsetsDirectional.only(start: pad, bottom: 12),
                title: const Text('Satellite Dashboard'),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xFF6C8CFF), Color(0xFF8E6CFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  ),
                ),
              ),
              actions: [
                IconButton(onPressed: () => Navigator.pushNamed(context, SatelliteAddUpdateScreen.routeName), icon: const Icon(Icons.add_circle_outline)),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(pad),
                child: GridView.count(
                  crossAxisCount: cross,
                  childAspectRatio: isPhone ? 1.9 : 2.2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _metricCard('Satellites', p.items.length.toString(), Icons.satellite_alt),
                    _metricCard('Active', (status['Active'] ?? 0).toString(), Icons.brightness_5),
                    _metricCard('Standby', (status['Standby'] ?? 0).toString(), Icons.pause_circle_outline),
                    _metricCard('Deorbited', (status['Deorbited'] ?? 0).toString(), Icons.rocket_launch_outlined),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: pad),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: orbit.entries.map((e) => _chipStat('${e.key}', e.value, isPhone)).toList(),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(pad, 16, pad, 8),
                child: Text('Recent', style: Theme.of(context).textTheme.titleLarge),
              ),
            ),
            SliverList.builder(
              itemCount: recent.length,
              itemBuilder: (ctx, i) {
                final s = recent[i];
                final hasImg = s.imageUrl.trim().isNotEmpty;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: pad, vertical: 6),
                  child: Card(
                    child: ListTile(
                      leading: hasImg ? CircleAvatar(backgroundImage: NetworkImage(s.imageUrl)) : const CircleAvatar(child: Icon(Icons.satellite_alt)),
                      title: Text(s.name),
                      subtitle: Text('NORAD ${s.noradId} • ${DateFormat.yMMMd().format(s.launchDate)} • ${s.orbitType} • ${s.status}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed(ctx, SatelliteDetailScreen.routeName, arguments: s.id),
                    ),
                  ),
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        );
      },
    );
  }

  Widget _metricCard(String title, String value, IconData icon) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF6C8CFF), Color(0xFF8E6CFF)])),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chipStat(String label, int value, bool isPhone) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isPhone ? 12 : 14, vertical: isPhone ? 8 : 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0x223F66FF), Color(0x228E6CFF)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x446C8CFF)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.auto_graph, size: 18), const SizedBox(width: 8), Text('$label • $value')]),
    );
  }
}
