import 'package:chatflow/Controllers/SettingCtrl/SettingCtrl.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:chatflow/views/EditProfileScreen/EditProfileScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SettingsScreen extends StatelessWidget {
  SettingsScreen({super.key});

  final Settingctrl ctrl = Get.put(Settingctrl());
  final box = GetStorage();

  @override
  Widget build(BuildContext context) {
    final String? uid = box.read<String>('uid');

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          "Settings",
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 18, bottom: 40),
        child: Column(
          children: [
            _sectionTitle(title: "Account", icon: Icons.person_outline_rounded),

            const SizedBox(height: 10),

            _settingsCard(
              children: [
                _settingsTile(
                  icon: Icons.person_outline_rounded,
                  title: "Edit Profile",
                  subtitle: "Change your name, photo and details",
                  onTap: () {
                    if (uid == null || uid.isEmpty) {
                      Get.snackbar(
                        "Error",
                        "User ID not found",
                        snackPosition: SnackPosition.BOTTOM,
                      );
                      return;
                    }

                    Get.to(() => EditProfileScreen(uid: uid));
                  },
                ),

                _settingsDivider(),

                _settingsTile(
                  icon: Icons.lock_outline_rounded,
                  title: "Privacy",
                  subtitle: "Manage your privacy settings",
                  onTap: () {},
                ),

                _settingsDivider(),

                _settingsTile(
                  icon: Icons.security_outlined,
                  title: "Security",
                  subtitle: "Security and account protection",
                  onTap: () {},
                ),
              ],
            ),

            const SizedBox(height: 24),

            _sectionTitle(
              title: "Chat",
              icon: Icons.chat_bubble_outline_rounded,
            ),

            const SizedBox(height: 10),

            _settingsCard(
              children: [
                _settingsTile(
                  icon: Icons.notifications_none_rounded,
                  title: "Notifications",
                  subtitle: "Message and call notifications",
                  onTap: () {},
                ),

                _settingsDivider(),

                _settingsTile(
                  icon: Icons.wallpaper_outlined,
                  title: "Chat Wallpaper",
                  subtitle: "Change chat background",
                  onTap: () {},
                ),

                _settingsDivider(),

                _settingsTile(
                  icon: Icons.data_usage_outlined,
                  title: "Storage and Data",
                  subtitle: "Manage storage and mobile data",
                  onTap: () {},
                ),
              ],
            ),

            const SizedBox(height: 24),

            _sectionTitle(title: "App", icon: Icons.apps_rounded),

            const SizedBox(height: 10),

            _settingsCard(
              children: [
                _settingsTile(
                  icon: Icons.info_outline_rounded,
                  title: "About ChatFlow",
                  subtitle: "Version 1.0.0",
                  onTap: () {},
                ),

                _settingsDivider(),

                _settingsTile(
                  icon: Icons.logout_rounded,
                  title: "Logout",
                  subtitle: "Sign out from your account",
                  isLogout: true,
                  onTap: () {
                    ctrl.logout();
                  },
                ),
              ],
            ),

            const SizedBox(height: 28),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.divider.withOpacity(0.55)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.primary, AppColors.secondary],
                      ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.chat_rounded,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "ChatFlow",
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 4),

                  const Text(
                    "Version 1.0.0",
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    "Simple • Secure • Connected",
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle({required String title, required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: AppColors.secondary, size: 17),
          ),

          const SizedBox(width: 9),

          Text(
            title,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsCard({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.divider.withOpacity(0.60)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(children: children),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    final Color iconColor = isLogout ? Colors.red : AppColors.secondary;

    final Color titleColor = isLogout ? Colors.red : AppColors.text;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isLogout
                            ? Colors.red.withOpacity(0.60)
                            : AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Icon(
                Icons.arrow_forward_ios_rounded,
                color: isLogout
                    ? Colors.red.withOpacity(0.70)
                    : AppColors.textMuted,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _settingsDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 76),
      child: Divider(
        height: 1,
        thickness: 0.7,
        color: AppColors.divider.withOpacity(0.65),
      ),
    );
  }
}
