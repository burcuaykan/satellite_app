import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/satellite_provider.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => SatelliteProvider(),
      child: const OrbitronApp(),
    ),
  );
}

class OrbitronApp extends StatelessWidget {
  const OrbitronApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0F13),
      ),
      home: const DashboardScreen(),
    );
  }
}
