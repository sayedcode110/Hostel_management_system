import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/owner/hostel_store.dart';
import '../constants/app_colors.dart';
import '../routes/app_routes.dart';
import 'app_header.dart' show OwnerNav;

class SidebarItem {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const SidebarItem({
    required this.title,
    required this.icon,
    required this.onTap,
  });
}

/// Deep-green gradient sidebar with gold logo tile and gold-outlined
/// active item. The user card at the bottom shows the profile photo, the
/// name + role, a Logout button, and (owner only) an Edit info button.
class AppSidebar extends StatelessWidget {
  final String appName;
  final String userName;
  final String userRole;
  final List<SidebarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  final VoidCallback? onProfileTap;
  final bool profileSelected;
  final Future<void> Function()? onLogout;

  /// Show the "Edit info" button. Null = decided by the role
  /// (owner: yes, hostel admin: no).
  final bool? showEditInfo;

  const AppSidebar({
    super.key,
    required this.appName,
    required this.userName,
    required this.userRole,
    required this.items,
    required this.selectedIndex,
    required this.onItemSelected,
    this.onProfileTap,
    this.profileSelected = false,
    this.onLogout,
    this.showEditInfo,
  });

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    if (onLogout != null) {
      await onLogout!();
    } else {
      await _defaultLogout();
    }
  }

  Future<void> _defaultLogout() async {
    await HostelStore.instance.stop();

    if (Get.isRegistered<AuthController>()) {
      await Get.find<AuthController>().logout();
    } else {
      await FirebaseAuth.instance.signOut();
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final initial = appName.isNotEmpty ? appName[0].toUpperCase() : 'H';
    final userInitial = userName.isNotEmpty ? userName[0].toUpperCase() : '?';

    final store = HostelStore.instance;
    final canEdit = showEditInfo ?? store.canEditHostelInfo;
    final roleText = userRole.isNotEmpty ? userRole : store.roleLabel;

    final VoidCallback openInfo =
        onProfileTap ??
        OwnerNav.openHostelInfo ??
        () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Hostel information is not connected yet'),
            ),
          );
        };

    return Container(
      width: 270,
      decoration: const BoxDecoration(gradient: AppColors.sidebarGradient),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 30, 22, 26),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFFE082), Color(0xFFFBBF24)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x55FBBF24),
                        blurRadius: 14,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    appName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 0, 24, 10),
            child: Text(
              'MENU',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ),
          // Items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final item = items[i];
                final selected = i == selectedIndex;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      hoverColor: Colors.white.withValues(alpha: 0.06),
                      onTap: () => onItemSelected(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFFFACC15).withValues(alpha: 0.14)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFFD4B53A)
                                : Colors.transparent,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item.icon,
                              size: 20,
                              color: selected ? Colors.white : Colors.white60,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : Colors.white70,
                                  fontSize: 15,
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // User card
          Container(
            margin: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: profileSelected ? 0.16 : 0.10,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: profileSelected
                    ? const Color(0xFFD4B53A)
                    : Colors.white.withValues(alpha: 0.18),
                width: profileSelected ? 1.2 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(14, 14, 6, canEdit ? 10 : 14),
                  child: Row(
                    children: [
                      _SidebarAvatar(initial: userInitial),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName.isEmpty ? 'Loading...' : userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              roleText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFFACC15),
                                fontWeight: FontWeight.w600,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Log out',
                        icon: const Icon(Icons.logout, color: Colors.white70),
                        onPressed: () => _confirmLogout(context),
                      ),
                    ],
                  ),
                ),
                if (canEdit)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: openInfo,
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Edit info'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFFD4B53A)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Profile photo with a small camera badge to change it.
class _SidebarAvatar extends StatefulWidget {
  final String initial;
  const _SidebarAvatar({required this.initial});

  @override
  State<_SidebarAvatar> createState() => _SidebarAvatarState();
}

class _SidebarAvatarState extends State<_SidebarAvatar> {
  bool _uploading = false;

  Future<void> _pickImage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _uploading) return;

    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image == null || !mounted) return;

      setState(() => _uploading = true);

      final bytes = await image.readAsBytes();
      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('${user.uid}.jpg');

      await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      final url = await ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'profileImage': url,
      }, SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile image updated successfully')),
      );
    } catch (e) {
      debugPrint('Upload error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile image upload failed')),
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Widget _avatar(String? url) {
    final hasImage = url != null && url.isNotEmpty;
    return CircleAvatar(
      radius: 19,
      backgroundColor: const Color(0xFFFACC15),
      backgroundImage: hasImage ? NetworkImage(url) : null,
      child: hasImage
          ? null
          : Text(
              widget.initial,
              style: const TextStyle(
                color: Color(0xFF1F2937),
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (uid == null)
            _avatar(null)
          else
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .snapshots(),
              builder: (context, snap) =>
                  _avatar(snap.data?.data()?['profileImage'] as String?),
            ),
          if (_uploading)
            const SizedBox(
              width: 38,
              height: 38,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Tooltip(
              message: 'Change profile photo',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _pickImage,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 11,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
