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
      elevation: 16.0,
      backgroundColor: Colors.white,

      child: ListView(
        padding: EdgeInsets.zero,

        children: [


          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: firestore
                .collection('users')
                .doc(GetStorage().read<String>('uid'))
                .snapshots(),

            builder: (context, snapshot) {

              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const UserAccountsDrawerHeader(
                  accountName: Text('Loading...'),
                  accountEmail: Text('Loading...'),
                  currentAccountPicture: CircleAvatar(
                    child: Icon(Icons.person),
                  ),
                );
              }

              if (snapshot.hasError ||
                  !snapshot.hasData ||
                  !snapshot.data!.exists) {
                return const UserAccountsDrawerHeader(
                  accountName: Text('User'),
                  accountEmail: Text(''),
                  currentAccountPicture: CircleAvatar(
                    child: Icon(Icons.person),
                  ),
                );
              }

              final data = snapshot.data!.data()!;

              final String name = data['name'] ?? '';
              final String email = data['email'] ?? '';
              final String image = data ['profileImage'] ?? '';

              return UserAccountsDrawerHeader(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                ),

                accountName: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                accountEmail: Text(email),

                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  backgroundImage: image.isNotEmpty? NetworkImage(image) : null,
                  child: image.isEmpty?Icon(
                    Icons.person,
                    size: 40,
                    color: AppColors.primary,
                  ):null,
                ),
              );
            },
          ),

    


          const SizedBox(height: 8),

      

          Card(
            elevation: 2.0,
            child: ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),

              onTap: () {
                Get.offAll(() => Dashboard());
              },
            ),
          ),


          Card(
            elevation: 2.0,
            child: ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Contacts'),

              onTap: () {
                Get.to(() => ContactScreen());
              },
            ),
          ),

       

          Card(
            elevation: 2.0,
            child: ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),

              onTap: () {
                Get.to(() => ProfileScreen());
              },
            ),
          ),

        

          Card(
            elevation: 2.0,
            child: ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),

              onTap: () {
                Get.to(() => SettingsScreen());
              },
            ),
          ),

          const SizedBox(height: 8),

          const Divider(
            indent: 15,
            endIndent: 15,
          ),

          const SizedBox(height: 5),

         

          Card(
            elevation: 2.0,
            child: ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.red,
              ),

              title: const Text(
                'Logout',
                style: TextStyle(
                  color: Colors.red,
                ),
              ),

              onTap: () {
                ctrl.logout();
              },
            ),
          ),
        ],
      ),
    );
  }
}
 
 








