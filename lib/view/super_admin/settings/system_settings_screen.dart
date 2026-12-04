import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SystemSettingsScreen extends StatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  State<SystemSettingsScreen> createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  bool maintenanceMode = false;
  bool allowApplications = true;
  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final doc = await _db.collection('system_settings').doc('general').get();

      if (doc.exists) {
        final data = doc.data()!;

        maintenanceMode = data['maintenanceMode'] == true;
        allowApplications = data['allowApplications'] != false;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Settings load failed: $e')));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _saveSettings() async {
    setState(() => saving = true);

    try {
      await _db.collection('system_settings').doc('general').set({
        'maintenanceMode': maintenanceMode,
        'allowApplications': allowApplications,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved successfully.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Save failed: $e')));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'System Settings',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Card(
                  elevation: 0,
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Maintenance Mode'),
                        subtitle: const Text(
                          'Enable or disable maintenance mode setting.',
                        ),
                        value: maintenanceMode,
                        onChanged: (value) {
                          setState(() => maintenanceMode = value);
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Allow Applications'),
                        subtitle: const Text(
                          'Allow residents to submit applications.',
                        ),
                        value: allowApplications,
                        onChanged: (value) {
                          setState(() => allowApplications = value);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: saving ? null : _saveSettings,
                  icon: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(saving ? 'Saving...' : 'Save Settings'),
                ),
              ],
            ),
    );
  }
}
