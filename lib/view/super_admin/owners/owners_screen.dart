import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/hero_banner.dart';
import '../../../firebase_options.dart';

class OwnersScreen extends StatefulWidget {
  const OwnersScreen({super.key});

  @override
  State<OwnersScreen> createState() => _OwnersScreenState();
}

class _OwnersScreenState extends State<OwnersScreen> {
  final searchController = TextEditingController();
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  String filter = 'All';

  CollectionReference<Map<String, dynamic>> get usersCollection =>
      firestore.collection('users');

  Stream<QuerySnapshot<Map<String, dynamic>>> get ownersStream =>
      usersCollection.where('role', isEqualTo: 'owner').snapshots();

  List<Map<String, String>> convertOwners(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    return docs.map((doc) {
      final data = doc.data();
      final rawStatus = (data['status'] ?? 'pending').toString().toLowerCase();

      return {
        'uid': doc.id,
        'name': (data['full_name'] ?? data['name'] ?? '').toString(),
        'email': (data['email'] ?? '').toString(),
        'phone': (data['phone'] ?? '').toString(),
        'location': (data['location'] ?? '').toString(),
        'hostels': (data['hostel_name'] ?? '').toString(),
        'hostelId': (data['hostelId'] ?? '').toString(),
        'status': rawStatus == 'active'
            ? 'Active'
            : rawStatus == 'suspended'
            ? 'Suspended'
            : 'Pending',
      };
    }).toList();
  }

  List<Map<String, String>> visible(List<Map<String, String>> records) {
    final query = searchController.text.trim().toLowerCase();

    return records.where((item) {
      final found = [
        item['name'],
        item['email'],
        item['phone'],
        item['location'],
        item['hostels'],
      ].any((value) => (value ?? '').toLowerCase().contains(query));

      return found && (filter == 'All' || item['status'] == filter);
    }).toList();
  }

  int count(List<Map<String, String>> records, String status) =>
      records.where((item) => item['status'] == status).length;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    String? label,
    String? hint,
    IconData? icon,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: AppColors.fieldFill,
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary, 1.5),
    );
  }

  ButtonStyle get _primaryButton => ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );

  RoundedRectangleBorder get _dialogShape =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));

  static const TextStyle _dialogTitle = TextStyle(
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  Future<FirebaseApp> _getSecondaryApp() async {
    try {
      return Firebase.app('ownerCreator');
    } catch (_) {
      return Firebase.initializeApp(
        name: 'ownerCreator',
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  }

  Future<void> openForm([Map<String, String>? item]) async {
    List<QueryDocumentSnapshot<Map<String, dynamic>>> hostels;

    try {
      final snapshot = await firestore.collection('hostels').get();
      final ownerUid = item?['uid'];

      hostels = snapshot.docs.where((doc) {
        final data = doc.data();
        final assignedOwner = (data['ownerId'] ?? '').toString();
        final hostelStatus = (data['status'] ?? 'active')
            .toString()
            .toLowerCase();
        final archived = data['archived'] == true;

        // Current owner ka hostel edit ke liye available rahega.
        if (assignedOwner == ownerUid && ownerUid != null) {
          return true;
        }

        // Naye owner ke liye sirf active, unassigned hostel.
        return assignedOwner.isEmpty && hostelStatus == 'active' && !archived;
      }).toList();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hostels load nahi huay: $error')));
      return;
    }

    if (!mounted) return;

    final controllers = <String, TextEditingController>{
      'name': TextEditingController(text: item?['name'] ?? ''),
      'email': TextEditingController(text: item?['email'] ?? ''),
      'phone': TextEditingController(text: item?['phone'] ?? ''),
      'location': TextEditingController(text: item?['location'] ?? ''),
      'password': TextEditingController(),
    };

    String? selectedHostelId = item?['hostelId'];

    if ((selectedHostelId == null || selectedHostelId.isEmpty) &&
        (item?['hostels'] ?? '').isNotEmpty) {
      final matches = hostels.where(
        (doc) => (doc.data()['name'] ?? '').toString() == item!['hostels'],
      );

      if (matches.length == 1) {
        selectedHostelId = matches.first.id;
      }
    }

    if (selectedHostelId != null &&
        !hostels.any((doc) => doc.id == selectedHostelId)) {
      selectedHostelId = null;
    }

    String status = item?['status'] ?? 'Active';
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: _dialogShape,
          title: Text(
            item == null ? 'Add Owner' : 'Edit Owner',
            style: _dialogTitle,
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _field(
                    'Name',
                    controllers['name']!,
                    icon: Icons.person_outline,
                  ),
                  _field(
                    'Email',
                    controllers['email']!,
                    keyboard: TextInputType.emailAddress,
                    icon: Icons.email_outlined,
                  ),
                  if (item == null)
                    _field(
                      'Password',
                      controllers['password']!,
                      icon: Icons.lock_outline,
                      obscureText: true,
                    ),
                  _field(
                    'Phone',
                    controllers['phone']!,
                    keyboard: TextInputType.phone,
                    icon: Icons.phone_outlined,
                  ),
                  _field(
                    'Location',
                    controllers['location']!,
                    icon: Icons.location_on_outlined,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedHostelId,
                      isExpanded: true,
                      decoration: _inputDecoration(
                        label: 'Assign Hostel',
                        icon: Icons.apartment_outlined,
                      ),
                      hint: const Text('Select an available hostel'),
                      items: hostels.map((doc) {
                        final name = (doc.data()['name'] ?? 'Unnamed Hostel')
                            .toString();

                        return DropdownMenuItem<String>(
                          value: doc.id,
                          child: Text(name, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: saving
                          ? null
                          : (value) {
                              setDialogState(() {
                                selectedHostelId = value;
                              });
                            },
                    ),
                  ),
                  if (hostels.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text(
                        'No available hostels. Create an active hostel first.',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: _inputDecoration(label: 'Status'),
                    items: const ['Active', 'Pending', 'Suspended']
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: saving
                        ? null
                        : (value) {
                            setDialogState(() {
                              status = value ?? status;
                            });
                          },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: _primaryButton,
              onPressed: saving
                  ? null
                  : () async {
                      final requiredFields = [
                        controllers['name']!,
                        controllers['email']!,
                        controllers['phone']!,
                        controllers['location']!,
                      ];

                      if (requiredFields.any(
                        (controller) => controller.text.trim().isEmpty,
                      )) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please complete all fields'),
                          ),
                        );
                        return;
                      }

                      if (selectedHostelId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please select a hostel'),
                          ),
                        );
                        return;
                      }

                      final email = controllers['email']!.text.trim();
                      final password = controllers['password']!.text.trim();

                      if (item == null && password.length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Password must be at least 6 characters',
                            ),
                          ),
                        );
                        return;
                      }

                      setDialogState(() => saving = true);

                      FirebaseAuth? secondaryAuth;
                      User? createdUser;

                      try {
                        final uid = item?['uid'];

                        if (item == null) {
                          final secondaryApp = await _getSecondaryApp();
                          secondaryAuth = FirebaseAuth.instanceFor(
                            app: secondaryApp,
                          );

                          final credential = await secondaryAuth
                              .createUserWithEmailAndPassword(
                                email: email,
                                password: password,
                              );

                          createdUser = credential.user;

                          if (createdUser == null) {
                            throw Exception(
                              'Authentication account not created',
                            );
                          }
                        }

                        final ownerUid = uid ?? createdUser!.uid;

                        final selectedHostel = hostels.firstWhere(
                          (doc) => doc.id == selectedHostelId,
                        );

                        final hostelName = (selectedHostel.data()['name'] ?? '')
                            .toString();

                        final firestoreStatus = status == 'Active'
                            ? 'active'
                            : status == 'Suspended'
                            ? 'suspended'
                            : 'pending';

                        final ownerRef = usersCollection.doc(ownerUid);
                        final newHostelRef = firestore
                            .collection('hostels')
                            .doc(selectedHostelId);

                        final oldHostelId = item?['hostelId'];

                        final oldHostelRef =
                            oldHostelId != null && oldHostelId.isNotEmpty
                            ? firestore.collection('hostels').doc(oldHostelId)
                            : null;

                        await firestore.runTransaction((transaction) async {
                          final newHostelSnapshot = await transaction.get(
                            newHostelRef,
                          );

                          DocumentSnapshot<Map<String, dynamic>>?
                          oldHostelSnapshot;

                          if (oldHostelRef != null &&
                              oldHostelRef.id != newHostelRef.id) {
                            oldHostelSnapshot = await transaction.get(
                              oldHostelRef,
                            );
                          }

                          if (!newHostelSnapshot.exists) {
                            throw Exception('Selected hostel no longer exists');
                          }

                          final newHostelData = newHostelSnapshot.data()!;
                          final assignedOwner = (newHostelData['ownerId'] ?? '')
                              .toString();

                          if (assignedOwner.isNotEmpty &&
                              assignedOwner != ownerUid) {
                            throw Exception(
                              'This hostel is already assigned to another owner',
                            );
                          }

                          if (oldHostelSnapshot != null &&
                              oldHostelSnapshot.exists) {
                            final oldData = oldHostelSnapshot.data()!;

                            if (oldData['ownerId'] == ownerUid) {
                              transaction.update(oldHostelRef!, {
                                'ownerId': FieldValue.delete(),
                                'ownerName': FieldValue.delete(),
                                'updatedAt': FieldValue.serverTimestamp(),
                              });
                            }
                          }

                          transaction.update(newHostelRef, {
                            'ownerId': ownerUid,
                            'ownerName': controllers['name']!.text.trim(),
                            'updatedAt': FieldValue.serverTimestamp(),
                          });

                          transaction.set(ownerRef, {
                            'uid': ownerUid,
                            'name': controllers['name']!.text.trim(),
                            'full_name': controllers['name']!.text.trim(),
                            'email': email,
                            'phone': controllers['phone']!.text.trim(),
                            'location': controllers['location']!.text.trim(),
                            'hostelId': selectedHostelId,
                            'hostel_name': hostelName,
                            'role': 'owner',
                            'status': firestoreStatus,
                            'updatedAt': FieldValue.serverTimestamp(),
                            if (item == null)
                              'createdAt': FieldValue.serverTimestamp(),
                          }, SetOptions(merge: true));
                        });

                        if (!dialogContext.mounted) return;

                        Navigator.pop(dialogContext);

                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              item == null
                                  ? 'Owner account created and hostel assigned'
                                  : 'Owner and hostel connection updated',
                            ),
                          ),
                        );
                      } catch (error) {
                        if (createdUser != null) {
                          try {
                            await createdUser.delete();
                          } catch (_) {
                            // Cleanup may require recent authentication.
                          }
                        }

                        if (dialogContext.mounted) {
                          setDialogState(() => saving = false);
                        }

                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Firebase error: $error')),
                        );
                      }
                    },
              child: saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(item == null ? 'Create Owner' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );

    for (final controller in controllers.values) {
      controller.dispose();
    }
  }

  Future<void> suspendOwner(Map<String, String> item) async {
    final uid = item['uid'];

    if (uid == null || uid.isEmpty) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: _dialogShape,
        title: const Text('Suspend owner?', style: _dialogTitle),
        content: const Text(
          'Owner ka status Suspended ho jayega. '
          'Profile aur hostel record delete nahi honge.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Suspend'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await usersCollection.doc(uid).update({
        'status': 'suspended',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Owner suspended successfully')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Suspend failed: $error')));
    }
  }

  void details(Map<String, String> item) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: _dialogShape,
        title: Text(item['name'] ?? 'Owner Details', style: _dialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: item.entries
              .where((entry) => entry.key != 'uid')
              .map(
                (entry) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    '${entry.key}: ${entry.value}',
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                ),
              )
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType keyboard = TextInputType.text,
    IconData? icon,
    bool obscureText = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        obscureText: obscureText,
        decoration: _inputDecoration(label: label, icon: icon),
      ),
    );
  }

  Color statusColor(String status) {
    if (status == 'Active') return AppColors.success;
    if (status == 'Pending') return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: ownersStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Firebase error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final records = convertOwners(snapshot.data?.docs ?? []);
          final filtered = visible(records);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeroBanner(
                  eyebrow: 'Owner management',
                  title: 'Owner Directory',
                  subtitle: 'Manage, review and update owner records',
                  stats: [
                    HeroStat('${records.length}', 'Total'),
                    HeroStat('${count(records, 'Active')}', 'Active'),
                    HeroStat('${count(records, 'Pending')}', 'Pending'),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: _sectionTitle('All Owners')),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () => openForm(),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Owner'),
                      style: _primaryButton,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _stat(
                      'Total',
                      records.length,
                      Icons.groups,
                      AppColors.primary,
                    ),
                    _stat(
                      'Active',
                      count(records, 'Active'),
                      Icons.check_circle,
                      AppColors.success,
                    ),
                    _stat(
                      'Pending',
                      count(records, 'Pending'),
                      Icons.schedule,
                      AppColors.warning,
                    ),
                    _stat(
                      'Suspended',
                      count(records, 'Suspended'),
                      Icons.block,
                      AppColors.error,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: AppDecor.card(),
                  child: Column(
                    children: [
                      TextField(
                        controller: searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: _inputDecoration(
                          hint: 'Search records...',
                          icon: Icons.search,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 8,
                          children: ['All', 'Active', 'Pending', 'Suspended']
                              .map(
                                (value) => ChoiceChip(
                                  label: Text(value),
                                  selected: filter == value,
                                  onSelected: (_) {
                                    setState(() => filter = value);
                                  },
                                  selectedColor: AppColors.primaryLight,
                                  labelStyle: TextStyle(
                                    color: filter == value
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  side: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (filtered.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 44),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.person_add_alt_1,
                                size: 42,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                records.isEmpty
                                    ? 'No owner records yet'
                                    : 'No matching records',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                records.isEmpty
                                    ? 'Create your first owner.'
                                    : 'Try another search or filter.',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ...filtered.map((item) => _tile(item)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _stat(String label, int value, IconData icon, Color color) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(18),
      decoration: AppDecor.card(),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tile(Map<String, String> item) {
    final status = item['status'] ?? 'Pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: AppDecor.card(radius: 14),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.person, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] ?? '',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  [
                    item['email'],
                    item['phone'],
                    item['location'],
                    item['hostels'],
                  ].where((value) => (value ?? '').isNotEmpty).join(' • '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor(status).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(
                color: statusColor(status),
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
            onSelected: (value) {
              if (value == 'view') {
                details(item);
              } else if (value == 'edit') {
                openForm(item);
              } else if (value == 'suspend') {
                suspendOwner(item);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'view', child: Text('View details')),
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              if (status != 'Suspended')
                const PopupMenuItem(
                  value: 'suspend',
                  child: Text('Suspend owner'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
