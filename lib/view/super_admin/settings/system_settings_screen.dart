import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Super admin only. Requires users/{uid}.role == 'superadmin'.
/// Always enforce the same rule in Firestore Security Rules.
class SystemSettingsScreen extends StatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  State<SystemSettingsScreen> createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();

  final _messageController = TextEditingController();
  final _supportEmailController = TextEditingController();

  // Current (editable) values
  bool maintenanceMode = false;
  bool allowApplications = true;
  bool allowRegistrations = true;

  // Last saved values (used to detect unsaved changes)
  bool _savedMaintenanceMode = false;
  bool _savedAllowApplications = true;
  bool _savedAllowRegistrations = true;
  String _savedMessage = '';
  String _savedSupportEmail = '';

  bool loading = true;
  bool saving = false;
  bool isSuperAdmin = false;
  String? loadError;
  DateTime? lastUpdated;
  String? lastUpdatedBy;

  DocumentReference<Map<String, dynamic>> get _settingsRef =>
      _db.collection('system_settings').doc('general');

  bool get _hasChanges =>
      maintenanceMode != _savedMaintenanceMode ||
      allowApplications != _savedAllowApplications ||
      allowRegistrations != _savedAllowRegistrations ||
      _messageController.text.trim() != _savedMessage ||
      _supportEmailController.text.trim() != _savedSupportEmail;

  @override
  void initState() {
    super.initState();
    _messageController.addListener(_refresh);
    _supportEmailController.addListener(_refresh);
    _init();
  }

  @override
  void dispose() {
    _messageController.removeListener(_refresh);
    _supportEmailController.removeListener(_refresh);
    _messageController.dispose();
    _supportEmailController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  // ---------------------------------------------------------------------------
  // Loading
  // ---------------------------------------------------------------------------

  Future<void> _init() async {
    setState(() {
      loading = true;
      loadError = null;
    });

    try {
      final user = _auth.currentUser;
      if (user == null) {
        isSuperAdmin = false;
        return;
      }

      final userDoc = await _db.collection('users').doc(user.uid).get();
      final role = (userDoc.data()?['role'] ?? '')
          .toString()
          .trim()
          .toLowerCase()
          .replaceAll(RegExp(r'[\s_-]+'), '');

      isSuperAdmin = role == 'superadmin';
      if (!isSuperAdmin) return;

      final doc = await _settingsRef.get();
      final data = doc.data();

      if (!mounted) return;

      final updatedAt = data?['updatedAt'];

      setState(() {
        maintenanceMode = data?['maintenanceMode'] == true;
        allowApplications = data?['allowApplications'] != false;
        allowRegistrations = data?['allowRegistrations'] != false;
        _messageController.text = (data?['maintenanceMessage'] ?? '')
            .toString();
        _supportEmailController.text = (data?['supportEmail'] ?? '').toString();
        lastUpdated = updatedAt is Timestamp ? updatedAt.toDate() : null;
        lastUpdatedBy = data?['updatedByEmail']?.toString();
        _markSaved();
      });
    } catch (e, stackTrace) {
      debugPrint('SETTINGS LOAD ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      setState(() {
        loadError = 'Settings load failed: $e';
      });
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _markSaved() {
    _savedMaintenanceMode = maintenanceMode;
    _savedAllowApplications = allowApplications;
    _savedAllowRegistrations = allowRegistrations;
    _savedMessage = _messageController.text.trim();
    _savedSupportEmail = _supportEmailController.text.trim();
  }

  void _discardChanges() {
    setState(() {
      maintenanceMode = _savedMaintenanceMode;
      allowApplications = _savedAllowApplications;
      allowRegistrations = _savedAllowRegistrations;
      _messageController.text = _savedMessage;
      _supportEmailController.text = _savedSupportEmail;
    });
  }

  // ---------------------------------------------------------------------------
  // Saving
  // ---------------------------------------------------------------------------

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: Colors.red)
                : null,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _saveSettings() async {
    if (saving || loading || loadError != null || !isSuperAdmin) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_hasChanges) return;

    // Extra confirmation when turning maintenance mode ON.
    if (maintenanceMode && !_savedMaintenanceMode) {
      final ok = await _confirm(
        title: 'Enable maintenance mode?',
        message: 'Users may be blocked from using the platform until you turn this off.',
        confirmLabel: 'Enable',
        destructive: true,
      );
      if (!ok) return;
    }

    setState(() => saving = true);

    try {
      final user = _auth.currentUser;

      await _settingsRef.set({
        'maintenanceMode': maintenanceMode,
        'maintenanceMessage': _messageController.text.trim(),
        'allowApplications': allowApplications,
        'allowRegistrations': allowRegistrations,
        'supportEmail': _supportEmailController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': user?.uid,
        'updatedByEmail': user?.email,
      }, SetOptions(merge: true));

      // Audit trail
      await _db.collection('audit_logs').add({
        'action': 'system_settings_updated',
        'performedBy': user?.uid,
        'performedByEmail': user?.email,
        'changes': {
          'maintenanceMode': maintenanceMode,
          'allowApplications': allowApplications,
          'allowRegistrations': allowRegistrations,
          'supportEmail': _supportEmailController.text.trim(),
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        _markSaved();
        lastUpdated = DateTime.now();
        lastUpdatedBy = user?.email;
      });

      _showSnack('Settings saved successfully.', Colors.green);
    } catch (e) {
      if (!mounted) return;
      _showSnack('Save failed: $e', Colors.red);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _confirm(
          title: 'Discard changes?',
          message: 'You have unsaved changes that will be lost.',
          confirmLabel: 'Discard',
          destructive: true,
        );
        if (leave && mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8FC),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (loadError != null) {
      return _centeredMessage(
        icon: Icons.cloud_off_outlined,
        message: loadError!,
        action: FilledButton.icon(
          onPressed: _init,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      );
    }

    if (!isSuperAdmin) {
      return _centeredMessage(
        icon: Icons.lock_outline,
        message: 'Access denied. Only super admins can manage system settings.',
      );
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'System Settings',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Manage general platform settings.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
          if (lastUpdated != null) ...[
            const SizedBox(height: 4),
            Text(
              'Last updated ${_formatDate(lastUpdated!)}'
              '${lastUpdatedBy != null ? ' by $lastUpdatedBy' : ''}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            ),
          ],
          const SizedBox(height: 20),

          if (maintenanceMode) _maintenanceBanner(),

          _sectionTitle('Platform Access'),
          _card(
            children: [
              SwitchListTile(
                title: const Text(
                  'Maintenance Mode',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Temporarily restrict access while maintenance is performed.',
                ),
                value: maintenanceMode,
                onChanged: saving
                    ? null
                    : (v) => setState(() => maintenanceMode = v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text(
                  'Allow Applications',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Allow residents to submit applications.'),
                value: allowApplications,
                onChanged: saving
                    ? null
                    : (v) => setState(() => allowApplications = v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text(
                  'Allow Registrations',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Allow new users to create accounts.'),
                value: allowRegistrations,
                onChanged: saving
                    ? null
                    : (v) => setState(() => allowRegistrations = v),
              ),
            ],
          ),
          const SizedBox(height: 20),

          _sectionTitle('Messaging'),
          _card(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _messageController,
                enabled: !saving,
                maxLines: 3,
                maxLength: 300,
                decoration: const InputDecoration(
                  labelText: 'Maintenance message',
                  hintText: 'Shown to users while maintenance mode is on.',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _supportEmailController,
                enabled: !saving,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Support email',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final v = (value ?? '').trim();
                  if (v.isEmpty) return null;
                  final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch(v);
                  return valid ? null : 'Enter a valid email address.';
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: (saving || !_hasChanges) ? null : _saveSettings,
                  icon: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(saving ? 'Saving...' : 'Save Settings'),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: (saving || !_hasChanges) ? null : _discardChanges,
                child: const Text('Discard'),
              ),
            ],
          ),
          if (_hasChanges && !saving) ...[
            const SizedBox(height: 8),
            const Text(
              'You have unsaved changes.',
              style: TextStyle(fontSize: 12, color: Colors.orange),
            ),
          ],
        ],
      ),
    );
  }

  Widget _maintenanceBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDBA74)),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Color(0xFFEA580C)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Maintenance mode is enabled. Users may be unable to access the platform.',
              style: TextStyle(color: Color(0xFF9A3412)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Color(0xFF334155),
        ),
      ),
    );
  }

  Widget _card({
    required List<Widget> children,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: padding,
        child: Column(children: children),
      ),
    );
  }

  Widget _centeredMessage({
    required IconData icon,
    required String message,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }
}
