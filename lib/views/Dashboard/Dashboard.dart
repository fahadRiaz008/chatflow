import 'package:chatflow/Controllers/DashboardCtrl/DashboardCtrl.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:chatflow/utils/CustomWidgets/custom_Drawr.dart';
import 'package:chatflow/views/ContactScreen/ContactScreen.dart';
import 'package:chatflow/views/HomeScreen/HomeScreen.dart';
import 'package:chatflow/views/ProfileScreen/ProfileScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

class Dashboard extends StatelessWidget {
  Dashboard({super.key});

  final DashboardCtrl ctrl = Get.put(DashboardCtrl());

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: AppColors.background,

        drawer: CustomDrawr(),

        body: Stack(
          children: [
            Positioned.fill(
              child: IndexedStack(
                index: ctrl.currentIndex.value,
                children: [Homescreen(), ContactScreen(), ProfileScreen()],
              ),
            ),

            // Bottom navigation bar
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.all(7),

                  decoration: BoxDecoration(
                    color: AppColors.surface.withOpacity(0.98),
                    borderRadius: BorderRadius.circular(24),

                    border: Border.all(color: Colors.white.withOpacity(0.08)),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 28,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),

                  child: GNav(
                    selectedIndex: ctrl.currentIndex.value,

                    onTabChange: (index) {
                      ctrl.changeIndex(index);
                    },

                    gap: 7,

                    iconSize: 22,

                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),

                    duration: const Duration(milliseconds: 350),

                    curve: Curves.easeOutCubic,

                    color: AppColors.textMuted,

                    activeColor: Colors.white,

                    tabBackgroundColor: AppColors.secondary.withOpacity(0.18),

                    rippleColor: AppColors.accent.withOpacity(0.12),

                    hoverColor: AppColors.secondary.withOpacity(0.08),

                    tabBorderRadius: 18,

                    textStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),

                    tabs: const [
                      GButton(
                        icon: Icons.home_outlined,
                        iconActiveColor: AppColors.accent,
                        text: 'Home',
                      ),

                      GButton(
                        icon: Icons.people_outline,
                        iconActiveColor: AppColors.accent,
                        text: 'Contacts',
                      ),

                      GButton(
                        icon: Icons.person_outline,
                        iconActiveColor: AppColors.accent,
                        text: 'Profile',
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Home floating button
            if (ctrl.currentIndex.value == 0)
              Positioned(
                right: 22,
                bottom: 92,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.secondary.withOpacity(0.30),
                        blurRadius: 18,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: Material(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(18),

                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),

                      onTap: () {
                        Get.to(() => ContactScreen());
                      },

                      child: const SizedBox(
                        width: 58,
                        height: 58,

                        child: Icon(
                          Icons.chat_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
