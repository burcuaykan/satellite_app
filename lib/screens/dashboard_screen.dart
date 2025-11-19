import 'package:flutter/material.dart';
import 'satellites_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DateTime targetTime = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Orbitron"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SatellitesScreen()),
              );
            },
            child: const Text("Manage Satellites"),
          ),
        ],
      ),
      body: Column(
        children: [
          // Time Selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Expanded(child: Text("Target Time")),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                      initialDate: targetTime,
                    );
                    if (picked != null) {
                      setState(() {
                        targetTime = DateTime(
                          picked.year,
                          picked.month,
                          picked.day,
                          targetTime.hour,
                          targetTime.minute,
                        );
                      });
                    }
                  },
                  child: Text(targetTime.toString()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
