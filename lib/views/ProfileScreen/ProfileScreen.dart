import 'package:chatflow/Controllers/profileCtrl/profileCtrl.dart';
import 'package:chatflow/utils/CustomWidgets/custom_Drawr.dart';
import 'package:chatflow/views/EditProfileScreen/EditProfileScreen.dart';
import 'package:chatflow/views/SettingScreen/SettingScreen.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final Profilectrl ctrl = Get.put(Profilectrl());

  final firestore = FirebaseFirestore.instance;
  final firebaseauth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ================= APP BAR =================
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: false,

        title: const Text(
          "My Profile",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 19,
          ),
        ),

        foregroundColor: Colors.white,

        iconTheme: const IconThemeData(color: Colors.white),
      ),

      drawer: CustomDrawr(),

      // ================= BODY =================
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: firestore
            .collection('users')
            .doc(firebaseauth.currentUser!.uid)
            .snapshots(),

        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.accent,
                strokeWidth: 2.5,
              ),
            );
          }

          // Error
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Profile load nahi ho saki',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          // No data
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text(
                'User profile nahi mili',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          final data = snapshot.data!.data()!;

          final String name = data['name'] ?? '';
          final String email = data['email'] ?? '';
          final String number = data['phone number'] ?? '';
          final String image = data['profileImage'] ?? '';

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),

            padding: const EdgeInsets.only(bottom: 120),

            child: Column(
              children: [
                // =====================================================
                // PROFILE HEADER
                // =====================================================
                Container(
                  width: double.infinity,

                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,

                      colors: [AppColors.primary, AppColors.secondary],
                    ),

                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                  ),

                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 25, 20, 30),

                    child: Column(
                      children: [
                        // Profile Image
                        Container(
                          width: 118,
                          height: 118,

                          padding: const EdgeInsets.all(4),

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                            color: Colors.white.withOpacity(0.20),

                            border: Border.all(
                              color: Colors.white.withOpacity(0.55),
                              width: 1.5,
                            ),
                          ),

                          child: CircleAvatar(
                            backgroundColor: AppColors.surface,

                            backgroundImage: image.isNotEmpty
                                ? NetworkImage(image)
                                : null,

                            child: image.isEmpty
                                ? const Icon(
                                    Icons.person_rounded,
                                    size: 58,
                                    color: AppColors.primary,
                                  )
                                : null,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Name
                        Text(
                          name.isEmpty ? 'User' : name,

                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Email
                        Container(
                          constraints: const BoxConstraints(maxWidth: 280),

                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),

                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),

                            borderRadius: BorderRadius.circular(20),

                            border: Border.all(
                              color: Colors.white.withOpacity(0.18),
                            ),
                          ),

                          child: Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,

                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // =====================================================
                // PERSONAL INFORMATION TITLE
                // =====================================================
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18),

                  child: Align(
                    alignment: Alignment.centerLeft,

                    child: Text(
                      "Personal Information",

                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // =====================================================
                // PERSONAL INFORMATION CARD
                // =====================================================
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14),

                  decoration: BoxDecoration(
                    color: AppColors.surface,

                    borderRadius: BorderRadius.circular(22),

                    border: Border.all(
                      color: AppColors.divider.withOpacity(0.60),
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),

                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),

                    child: Column(
                      children: [
                        // FULL NAME
                        _profileInfoTile(
                          icon: Icons.person_outline_rounded,
                          title: "Full Name",
                          value: name,
                        ),

                        _divider(),

                        // EMAIL
                        _profileInfoTile(
                          icon: Icons.email_outlined,
                          title: "Email Address",
                          value: email,
                        ),

                        _divider(),

                        // PHONE
                        _profileInfoTile(
                          icon: Icons.phone_outlined,
                          title: "Phone Number",
                          value: number,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // =====================================================
                // ACCOUNT TITLE
                // =====================================================
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18),

                  child: Align(
                    alignment: Alignment.centerLeft,

                    child: Text(
                      "Account",

                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // =====================================================
                // ACCOUNT CARD
                // =====================================================
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14),

                  decoration: BoxDecoration(
                    color: AppColors.surface,

                    borderRadius: BorderRadius.circular(22),

                    border: Border.all(
                      color: AppColors.divider.withOpacity(0.60),
                    ),
                  ),

                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),

                    child: Column(
                      children: [
                        // EDIT PROFILE
                        _actionTile(
                          icon: Icons.edit_outlined,
                          title: "Edit Profile",
                          subtitle: "Update your personal information",

                          onTap: () {
                            final box = GetStorage();

                            final String? userUid = box.read<String>('uid');

                            print("UID: $userUid");

                            if (userUid == null || userUid.isEmpty) {
                              Get.snackbar(
                                'Error',
                                'UID GetStorage mein nahi mili',
                                snackPosition: SnackPosition.BOTTOM,
                              );

                              return;
                            }

                            Get.to(() => EditProfileScreen(uid: userUid));
                          },
                        ),

                        _divider(),

                        // SETTINGS
                        _actionTile(
                          icon: Icons.settings_outlined,
                          title: "Settings",
                          subtitle: "Manage your app preferences",

                          onTap: () {
                            Get.to(() => SettingsScreen());
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // =====================================================
                // LOGOUT
                // =====================================================
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14),

                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.05),

                    borderRadius: BorderRadius.circular(22),

                    border: Border.all(color: Colors.red.withOpacity(0.12)),
                  ),

                  child: Material(
                    color: Colors.transparent,

                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),

                      onTap: () {
                        // Logout logic
                      },

                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),

                        child: Row(
                          children: [
                            // Icon
                            Container(
                              width: 46,
                              height: 46,

                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.10),

                                borderRadius: BorderRadius.circular(14),
                              ),

                              child: const Icon(
                                Icons.logout_rounded,
                                color: Colors.red,
                              ),
                            ),

                            const SizedBox(width: 14),

                            // Text
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  Text(
                                    "Logout",

                                    style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),

                                  SizedBox(height: 4),

                                  Text(
                                    "Sign out from your account",

                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Arrow
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.red,
                              size: 15,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // DIVIDER
  // ============================================================

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.only(left: 76),

      child: Divider(
        height: 1,
        thickness: 0.7,
        color: AppColors.divider.withOpacity(0.65),
      ),
    );
  }

  // ============================================================
  // PROFILE INFORMATION TILE
  // ============================================================

  Widget _profileInfoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),

      child: Row(
        children: [
          // Icon
          Container(
            width: 46,
            height: 46,

            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.10),

              borderRadius: BorderRadius.circular(14),
            ),

            child: Icon(icon, color: AppColors.secondary, size: 22),
          ),

          const SizedBox(width: 14),

          // Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  value.isEmpty ? 'Not available' : value,

                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ACCOUNT ACTION TILE
  // ============================================================

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

          child: Row(
            children: [
              // Icon
              Container(
                width: 46,
                height: 46,

                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.10),

                  borderRadius: BorderRadius.circular(14),
                ),

                child: Icon(icon, color: AppColors.secondary, size: 22),
              ),

              const SizedBox(width: 14),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,

                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,

                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              // Arrow
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.textMuted,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
