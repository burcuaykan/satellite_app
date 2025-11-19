import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/satellite.dart';
import '../state/satellite_provider.dart';

class SatellitesScreen extends StatefulWidget {
  const SatellitesScreen({super.key});

  @override
  State<SatellitesScreen> createState() => _SatellitesScreenState();
}

class _SatellitesScreenState extends State<SatellitesScreen> {
  final _formKey = GlobalKey<FormState>();

  bool dialogOpen = false;
  SatelliteModel? editingSatellite;

  String searchQuery = "";

  // Form fields
  final nameCtrl = TextEditingController();
  final noradCtrl = TextEditingController();
  final tle1Ctrl = TextEditingController();
  final tle2Ctrl = TextEditingController();
  final descCtrl = TextEditingController();

  void resetForm() {
    nameCtrl.clear();
    noradCtrl.clear();
    tle1Ctrl.clear();
    tle2Ctrl.clear();
    descCtrl.clear();
    editingSatellite = null;
  }

  void openAddDialog() {
    resetForm();
    setState(() => dialogOpen = true);
  }

  void openEditDialog(SatelliteModel sat) {
    editingSatellite = sat;
    nameCtrl.text = sat.name;
    noradCtrl.text = sat.noradId;
    tle1Ctrl.text = sat.tleLine1;
    tle2Ctrl.text = sat.tleLine2;
    descCtrl.text = sat.description ?? "";
    setState(() => dialogOpen = true);
  }

  void saveSatellite() {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<SatelliteProvider>();

    if (editingSatellite != null) {
      // Update
      provider.updateSatellite(
        editingSatellite!.id,
        SatelliteModel(
          id: editingSatellite!.id,
          name: nameCtrl.text.trim(),
          noradId: noradCtrl.text.trim(),
          tleLine1: tle1Ctrl.text.trim(),
          tleLine2: tle2Ctrl.text.trim(),
          description: descCtrl.text.trim().isEmpty
              ? null
              : descCtrl.text.trim(),
        ),
      );
    } else {
      // Add new
      provider.addSatellite(
        SatelliteModel(
          id: const Uuid().v4(),
          name: nameCtrl.text.trim(),
          noradId: noradCtrl.text.trim(),
          tleLine1: tle1Ctrl.text.trim(),
          tleLine2: tle2Ctrl.text.trim(),
          description: descCtrl.text.trim().isEmpty
              ? null
              : descCtrl.text.trim(),
        ),
      );
    }

    setState(() => dialogOpen = false);
    resetForm();
  }

  void deleteSatellite(String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E232A),
        title: const Text("Delete Satellite"),
        content:
            const Text("Are you sure you want to delete this satellite?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              context.read<SatelliteProvider>().deleteSatellite(id);
              Navigator.pop(context);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final satellites = context.watch<SatelliteProvider>().satellites;

    final filtered = satellites.where((sat) {
      return sat.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          sat.noradId.contains(searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Satellites"),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text("Add Satellite", style: TextStyle(color: Colors.white)),
            onPressed: openAddDialog,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search Bar
            TextField(
              decoration: const InputDecoration(
                hintText: "Search satellites by name or NORAD ID...",
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => searchQuery = value),
            ),
            const SizedBox(height: 16),

            // List
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text("No satellites found"))
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (_, index) {
                        final sat = filtered[index];

                        return Card(
                          color: const Color(0xFF171C25),
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Text(sat.name),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("NORAD: ${sat.noradId}"),
                                if (sat.description != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      sat.description!,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                Text("Line 1: ${sat.tleLine1}",
                                    style: const TextStyle(
                                        fontFamily: "monospace", fontSize: 12)),
                                Text("Line 2: ${sat.tleLine2}",
                                    style: const TextStyle(
                                        fontFamily: "monospace", fontSize: 12)),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.white),
                                  onPressed: () => openEditDialog(sat),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => deleteSatellite(sat.id),
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // Add/Edit Dialog
      floatingActionButton: null,
      bottomSheet: dialogOpen ? _buildDialog(context) : null,
    );
  }

  Widget _buildDialog(BuildContext context) {
    return Container(
      color: const Color(0xFF1E232A),
      padding: const EdgeInsets.all(20),
      height: 520,
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                editingSatellite != null
                    ? "Edit Satellite"
                    : "Add Satellite",
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Satellite Name"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: noradCtrl,
                decoration: const InputDecoration(labelText: "NORAD ID"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: tle1Ctrl,
                decoration: const InputDecoration(labelText: "TLE Line 1"),
                validator: (v) => v!.isEmpty ? "Required" : null,
                maxLines: 2,
              ),
              TextFormField(
                controller: tle2Ctrl,
                decoration: const InputDecoration(labelText: "TLE Line 2"),
                validator: (v) => v!.isEmpty ? "Required" : null,
                maxLines: 2,
              ),
              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: "Description (optional)"),
                maxLines: 2,
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: saveSatellite,
                    child: Text(editingSatellite != null ? "Update" : "Add"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => dialogOpen = false),
                    child: const Text("Cancel"),
                  ),
                )
              ])
            ],
          ),
        ),
      ),
    );
  }
}
