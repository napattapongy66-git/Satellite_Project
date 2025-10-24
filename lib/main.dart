import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'providers/satellite_provider.dart';

import '../screens/satellite_dashboard_screen.dart';
import '../screens/satellite_list_screen.dart';
import '../screens/satellite_detail_screen.dart';
import '../screens/satellite_add_update_screen.dart';
import '../screens/satellite_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  final provider = SatelliteProvider();
  await provider.bootstrap();
  runApp(ChangeNotifierProvider.value(value: provider, child: const SatelliteApp()));
}

class SatelliteApp extends StatelessWidget {
  const SatelliteApp({super.key});
  ThemeData _theme(Brightness b) {
    final base = ThemeData(useMaterial3: true, brightness: b, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C8CFF), brightness: b));
    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme),
      scaffoldBackgroundColor: b == Brightness.dark ? const Color(0xFF0B0F1A) : const Color(0xFFF5F7FF),
      appBarTheme: AppBarTheme(backgroundColor: Colors.transparent, elevation: 0, titleTextStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 20, color: b == Brightness.dark ? Colors.white : Colors.black)),
      cardTheme: const CardThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))), elevation: 0, margin: EdgeInsets.all(12)),
    );
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Satellite',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ThemeMode.dark,
      routes: {
        SatelliteHomeShell.routeName: (_) => const SatelliteHomeShell(),
        SatelliteDashboardScreen.routeName: (_) => const SatelliteDashboardScreen(),
        SatelliteListScreen.routeName: (_) => const SatelliteListScreen(),
        SatelliteDetailScreen.routeName: (_) => const SatelliteDetailScreen(),
        SatelliteAddUpdateScreen.routeName: (_) => const SatelliteAddUpdateScreen(),
        SatelliteProfileScreen.routeName: (_) => const SatelliteProfileScreen(),
      },
      initialRoute: SatelliteHomeShell.routeName,
    );
  }
}

class SatelliteHomeShell extends StatefulWidget {
  static const routeName = '/';
  const SatelliteHomeShell({super.key});
  @override
  State<SatelliteHomeShell> createState() => _SatelliteHomeShellState();
}

class _SatelliteHomeShellState extends State<SatelliteHomeShell> {
  int idx = 0;
  final pages = const [SatelliteDashboardScreen(), SatelliteListScreen(), SatelliteProfileScreen()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (v) => setState(() => idx = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.satellite_alt_outlined), selectedIcon: Icon(Icons.satellite_alt), label: 'Satellites'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
