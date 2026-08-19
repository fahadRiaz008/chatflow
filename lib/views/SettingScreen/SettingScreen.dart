import 'package:chatflow/Controllers/SettingCtrl/SettingCtrl.dart';
import 'package:chatflow/Controllers/profileCtrl/profileCtrl.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:chatflow/views/EditProfileScreen/EditProfileScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';


class SettingsScreen extends StatelessWidget {
   SettingsScreen({super.key});
  final Settingctrl ctrl = Get.put(Settingctrl());
  final box= GetStorage();
   

  @override
  Widget build(BuildContext context) {
    final String? uid = box.read<String>('uid');
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Settings",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // Account Section
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 8, 8, 5),
            child: Text(
              "Account",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Icon(Icons.person_outline, color: AppColors.primary),
                  ),
                  title: const Text(
                    "Edit Profile",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text("Change your name, photo and details"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Get.to(()=>EditProfileScreen(uid: uid!));
                  },
                ),

                const Divider(indent: 70),

                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Icon(Icons.lock_outline, color: AppColors.primary),
                  ),
                  title: const Text(
                    "Privacy",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text("Manage your privacy settings"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // Privacy
                  },
                ),

                const Divider(indent: 70),

                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Icon(
                      Icons.security_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    "Security",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text("Security and account protection"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // Security
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 8, 8, 5),
            child: Text(
              "Chat",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Icon(
                      Icons.notifications_none,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    "Notifications",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text("Message and call notifications"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // Notifications
                  },
                ),

                const Divider(indent: 70),

                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Icon(
                      Icons.wallpaper_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    "Chat Wallpaper",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text("Change chat background"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // Chat Wallpaper
                  },
                ),

                const Divider(indent: 70),

                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Icon(
                      Icons.data_usage_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    "Storage and Data",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text("Manage storage and mobile data"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // Storage and Data
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // App Section
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 8, 8, 5),
            child: Text(
              "App",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Icon(Icons.info_outline, color: AppColors.primary),
                  ),
                  title: const Text(
                    "About ChatFlow",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text("Version 1.0.0"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // About
                  },
                ),

                const Divider(indent: 70),

                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.red.withOpacity(0.1),
                    child: const Icon(Icons.logout, color: Colors.red),
                  ),
                  title: const Text(
                    "Logout",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    ctrl.logout();
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Center(
            child: Text(
              "ChatFlow",
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 5),

          const Center(
            child: Text(
              "Version 1.0.0",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
