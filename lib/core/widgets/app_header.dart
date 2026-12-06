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

/// Lets AppHeader know it is inside the owner panel.
/// OwnerLayout sets this in initState and clears it in dispose.
class OwnerNav {
  static void Function()? openHostelInfo;
}

/// Top bar: title (left) and a green Logout button (right, flush with the
/// edge). In the owner panel on wide screens the Logout button lives in the
/// sidebar instead.
///
/// Inside the owner panel the profile photo, name pill and Hostel
/// Information access live in the sidebar user card, so the header shows
/// only the title and Logout. In other panels the photo (tap to change) and
/// the user pill are still shown.
class AppHeader extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String userName;

  /// Optional. If null, the role is read from the user's Firestore document.
  final String? role;

  final bool showProfile;
  final bool showLogout;

  /// Optional custom logout. Defaults to AuthController.logout().
  final VoidCallback? onLogout;

  const AppHeader({
    super.key,
    required this.title,
    this.showProfile = true,
    this.showLogout = true,
    this.subtitle,
    this.userName = 'Admin',
    this.role,
    this.onLogout,
  });

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader> {
  String? profileImageUrl;
  String? roleFromDb;
  bool isUploading = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!mounted) return;

      final data = doc.data();
      setState(() {
        profileImageUrl = data?['profileImage'];
        final r = data?['role'];
        roleFromDb = r is String && r.isNotEmpty ? r : null;
      });
    } catch (e) {
      debugPrint('Profile load error: $e');
    }
  }

  Future<void> pickProfileImage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || isUploading) return;

    try {
      final picker = ImagePicker();

      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null || !mounted) return;

      setState(() {
        isUploading = true;
      });

      final bytes = await image.readAsBytes();

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('${user.uid}.jpg');

      await storageRef.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      final downloadUrl = await storageRef.getDownloadURL();

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'profileImage': downloadUrl,
      }, SetOptions(merge: true));

      if (!mounted) return;

      setState(() {
        profileImageUrl = downloadUrl;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile image updated successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile image upload failed')),
      );

      debugPrint('Upload error: $e');
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  /// Signs out and goes back to the login screen.
  Future<void> _logout() async {
    // Stop the Firestore listeners first, so they don't throw
    // permission errors after sign-out.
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
    final role = (widget.role ?? roleFromDb)?.toUpperCase();
    final pillText = role == null || role.isEmpty
        ? widget.userName
        : '${widget.userName}  ·  $role';

    // Only set inside the owner panel. There, photo / name / hostel info
    // are in the sidebar, so they are hidden here.
    final inOwnerPanel = OwnerNav.openHostelInfo != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final avatarRadius = isMobile ? 18.0 : 21.0;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 28,
            vertical: isMobile ? 12 : 16,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              // ---------- Title (takes ALL free space, pushes the rest right) ----------
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isMobile ? 20 : 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (widget.subtitle != null &&
                        widget.subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // ---------- Profile photo (not in owner panel) ----------
              if (!inOwnerPanel && widget.showProfile)
                Tooltip(
                  message: 'Change profile photo',
                  child: InkWell(
                    onTap: pickProfileImage,
                    borderRadius: BorderRadius.circular(30),
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        CircleAvatar(
                          radius: avatarRadius,
                          backgroundColor: AppColors.primaryLight,
                          backgroundImage: profileImageUrl != null
                              ? NetworkImage(profileImageUrl!)
                              : null,
                          child: profileImageUrl == null
                              ? const Icon(
                                  Icons.person_outline_rounded,
                                  color: AppColors.primary,
                                )
                              : null,
                        ),
                        if (isUploading)
                          SizedBox(
                            width: avatarRadius * 2,
                            height: avatarRadius * 2,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

              // ---------- User name pill (not in owner panel) ----------
              if (!isMobile && !inOwnerPanel && widget.showProfile) ...[
                const SizedBox(width: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 260),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.fieldFill,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      pillText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],

              // ---------- Logout ----------
              // Owner panel on wide screens: logout is in the sidebar.
              if (widget.showLogout && !(inOwnerPanel && !isMobile)) ...[
                const SizedBox(width: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: widget.onLogout ?? _logout,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 14 : 24,
                      vertical: 12,
                    ),
                    decoration: AppDecor.greenButton(),
                    child: isMobile
                        ? const Icon(
                            Icons.logout,
                            color: Colors.white,
                            size: 18,
                          )
                        : const Text(
                            'Logout',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
