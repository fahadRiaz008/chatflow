import 'package:chatflow/Controllers/DrawerCtrl/Drawerctrl.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:chatflow/views/ContactScreen/ContactScreen.dart';
import 'package:chatflow/views/Dashboard/Dashboard.dart';
import 'package:chatflow/views/ProfileScreen/ProfileScreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../views/SettingScreen/SettingScreen.dart';

class CustomDrawr extends StatelessWidget {
  CustomDrawr({super.key});

  final Drawerctrl ctrl = Get.put(Drawerctrl());
  final firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.82,
      backgroundColor: AppColors.background,
      elevation: 0,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),

      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: firestore
                .collection('users')
                .doc(GetStorage().read<String>('uid'))
                .snapshots(),

            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildHeader(
                  name: 'Loading...',
                  email: 'Loading...',
                  image: '',
                );
              }

              if (snapshot.hasError ||
                  !snapshot.hasData ||
                  !snapshot.data!.exists) {
                return _buildHeader(name: 'User', email: '', image: '');
              }

              final data = snapshot.data!.data()!;

              final String name = data['name'] ?? '';
              final String email = data['email'] ?? '';
              final String image = data['profileImage'] ?? '';

              return _buildHeader(name: name, email: email, image: image);
            },
          ),

          const SizedBox(height: 18),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              'MENU',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ),

          const SizedBox(height: 8),

          _drawerItem(
            icon: Icons.home_rounded,
            title: 'Home',
            onTap: () {
              Get.offAll(() => Dashboard());
            },
            isActive: true,
          ),

          _drawerItem(
            icon: Icons.people_alt_rounded,
            title: 'Contacts',
            onTap: () {
              Get.to(() => ContactScreen());
            },
          ),

          _drawerItem(
            icon: Icons.person_rounded,
            title: 'Profile',
            onTap: () {
              Get.to(() => ProfileScreen());
            },
          ),

          _drawerItem(
            icon: Icons.settings_rounded,
            title: 'Settings',
            onTap: () {
              Get.to(() => SettingsScreen());
            },
          ),

          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Divider(
              color: AppColors.divider.withOpacity(0.7),
              height: 1,
            ),
          ),

          const SizedBox(height: 18),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              'ACCOUNT',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ),

          const SizedBox(height: 8),

          _drawerItem(
            icon: Icons.logout_rounded,
            title: 'Logout',
            onTap: () {
              ctrl.logout();
            },
            isLogout: true,
          ),

          const SizedBox(height: 30),

          Center(
            child: Column(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'ChatFlow',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  'Connect. Chat. Flow.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget _buildHeader({
    required String name,
    required String email,
    required String image,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 55, 22, 24),

      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFF241B4B), AppColors.secondary],
        ),

        borderRadius: BorderRadius.only(bottomRight: Radius.circular(30)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 68,
                height: 68,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.accent, AppColors.secondary],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.25),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  backgroundColor: AppColors.surface,

                  backgroundImage: image.isNotEmpty
                      ? NetworkImage(image)
                      : null,

                  child: image.isEmpty
                      ? const Icon(
                          Icons.person_rounded,
                          size: 34,
                          color: AppColors.textSecondary,
                        )
                      : null,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.65),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),

                const SizedBox(width: 9),

                Text(
                  'Available to chat',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isActive = false,
    bool isLogout = false,
  }) {
    final Color iconColor = isLogout
        ? AppColors.error
        : isActive
        ? AppColors.accent
        : AppColors.textSecondary;

    final Color textColor = isLogout
        ? AppColors.error
        : isActive
        ? AppColors.text
        : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: isActive
            ? AppColors.secondary.withOpacity(0.10)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(15),

        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),

          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),

            decoration: isActive
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: AppColors.secondary.withOpacity(0.10),
                    ),
                  )
                : null,

            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,

                  decoration: BoxDecoration(
                    color: isLogout
                        ? AppColors.error.withOpacity(0.08)
                        : isActive
                        ? AppColors.secondary.withOpacity(0.13)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(11),
                  ),

                  child: Icon(icon, size: 20, color: iconColor),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),

                if (isActive)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  )
                else if (!isLogout)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 19,
                    color: AppColors.textMuted.withOpacity(0.6),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
