import 'package:chatflow/Controllers/DashboardCtrl/DashboardCtrl.dart';
import 'package:chatflow/views/ProfileScreen/ProfileScreen.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:chatflow/utils/CustomWidgets/custom_text_form_field.dart';
import 'package:chatflow/views/ChatScreen/ChatScreen.dart';
import 'package:chatflow/views/ContactScreen/ContactScreen.dart';
import 'package:chatflow/views/HomeScreen/HomeScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Dashboard extends StatelessWidget {
  Dashboard({super.key});
  final DashboardCtrl Ctrl = Get.put(DashboardCtrl());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: Ctrl.currentIndex.value,

          onTap: (index) {
            Ctrl.changeIndex(index);
          },
          backgroundColor: AppColors.primary,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.grey,
          elevation: 10,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people),
              label: 'Contacts',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),

      body: Obx(() {
        if (Ctrl.currentIndex.value == 0) {
          return Homescreen();
        } else if (Ctrl.currentIndex.value == 1) {
          return  ContactScreen();
        } else {
          return ProfileScreen();
        }
      }),
    );
  }
}
