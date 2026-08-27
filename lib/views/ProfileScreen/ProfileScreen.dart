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
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "My Profile",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      drawer: CustomDrawr(),

      body: StreamBuilder(
        stream: firestore
            .collection('users')
            .doc(firebaseauth.currentUser!.uid)
            .snapshots(),

        builder: (context, snapshot) {
          print(firebaseauth.currentUser!.uid);
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF0D9488)),
            );
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Profile load nahi ho saki'));
          }

          // if (!snapshot.hasData || !snapshot.data!.exists) {
          //   return const Center(child: Text('User profile nahi mili'));
          // }

          final data = snapshot.data!.data()!;

          final String name = data['name'] ?? '';
          final String email = data['email'] ?? '';
          final String number = data['phone number'] ?? '';
          final String image = data['profileImage'] ?? '';

          return SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 25, bottom: 30),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 55,
                            backgroundColor: Colors.white,
                            backgroundImage: image.isNotEmpty
                                ? NetworkImage(image)
                                : null,
                            child: image.isEmpty
                                ? Icon(
                                    Icons.person,
                                    size: 65,
                                    color: AppColors.primary,
                                  )
                                : null,
                          ),
                        ],
                      ),

                      SizedBox(height: 12),

                      Text(
                        name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 5),

                      Text(
                        email,
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 15),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          child: Icon(
                            Icons.person_outline,
                            color: AppColors.primary,
                          ),
                        ),
                        title: Text(
                          "Name",
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                        subtitle: Text(
                          name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),

                      Divider(indent: 70),

                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          child: Icon(
                            Icons.email_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                        title: const Text(
                          "Email",
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                        subtitle: Text(
                          email,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),

                      const Divider(indent: 70),

                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          child: Icon(
                            Icons.phone_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                        title: const Text(
                          "Phone",
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                        subtitle: Text(
                          number,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 15),

                // Edit Profile
                Card(
                  margin: EdgeInsets.symmetric(horizontal: 15),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Icon(
                        Icons.edit_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    title: const Text(
                      "Edit Profile",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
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
                ),

                SizedBox(height: 10),

                // Settings
                Card(
                  margin: EdgeInsets.symmetric(horizontal: 15),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Icon(
                        Icons.settings_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(
                      "Settings",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Get.to(() => SettingsScreen());
                    },
                  ),
                ),

                SizedBox(height: 10),

                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 15),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.red.withValues(alpha: 0.1),
                      child: const Icon(Icons.logout, color: Colors.red),
                    ),
                    title: const Text(
                      "Logout",
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      // Logout
                    },
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          );
        },
      ),
    );
  }
}
