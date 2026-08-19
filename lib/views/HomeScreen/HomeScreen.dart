import 'package:chatflow/utils/CustomWidgets/custom_Drawr.dart';
import 'package:chatflow/views/ProfileScreen/ProfileScreen.dart';
import 'package:chatflow/Controllers/homectrl/homectrl.dart';
import 'package:chatflow/views/SettingScreen/SettingScreen.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:chatflow/views/ChatScreen/ChatScreen.dart';
import 'package:chatflow/views/ContactScreen/ContactScreen.dart';
import 'package:chatflow/views/Dashboard/Dashboard.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class Homescreen extends StatelessWidget {
  Homescreen({super.key});

  final Homectrl ctrl = Get.put(Homectrl());
  final firestore = FirebaseFirestore.instance.collection('users').snapshots();
  final auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => ContactScreen());
        },
        backgroundColor: AppColors.primary,
        elevation: 5,
        child: Icon(Icons.chat_rounded, color: Colors.white),
      ),
      // bottomNavigationBar: Obx(
      //   () => BottomNavigationBar(
      //     currentIndex: Ctrl.currentIndex.value,

      //     onTap: (index) {
      //       Ctrl.changeIndex(index);
      //     },
      //     backgroundColor: AppColors.primary,
      //     selectedItemColor: Colors.white,
      //     unselectedItemColor: Colors.grey,
      //     elevation: 10,
      //     items: const [
      //       BottomNavigationBarItem(
      //         icon: Icon(Icons.home_outlined),
      //         activeIcon: Icon(Icons.home),
      //         label: 'Home',
      //       ),
      //       BottomNavigationBarItem(
      //         icon: Icon(Icons.people_outline),
      //         activeIcon: Icon(Icons.people),
      //         label: 'Contacts',
      //       ),
      //       BottomNavigationBarItem(
      //         icon: Icon(Icons.person_outline),
      //         activeIcon: Icon(Icons.person),
      //         label: 'Profile',
      //       ),
      //     ],
      //   ),
      // ),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white,
              child: Image.asset(
                "assets/images/logo.png",
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
              ),
            ),

            SizedBox(width: 10),

            Text(
              "ChatFlow",
              style: TextStyle(
                fontSize: 20,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.camera_alt_outlined),
            onPressed: () {
              // Handle camera action
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),

            elevation: 8,

            onSelected: (value) {
              if (value == 'new_group') {
                print("New Group");
              } else if (value == 'new_community') {
                print("New Community");
              } else if (value == 'starred') {
                print("Starred Messages");
              } else if (value == 'linked_devices') {
                print("Linked Devices");
              } else if (value == 'settings') {
                print("Settings");
              }
            },

            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'new_group',
                child: Row(
                  children: [
                    Icon(
                      Icons.group_add_rounded,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "New Group",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'new_community',
                child: Row(
                  children: [
                    Icon(
                      Icons.groups_rounded,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "New Community",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'starred',
                child: Row(
                  children: [
                    Icon(
                      Icons.star_border_rounded,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Starred Messages",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'linked_devices',
                child: Row(
                  children: [
                    Icon(
                      Icons.devices_rounded,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Linked Devices",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const PopupMenuDivider(),

              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(
                      Icons.settings_outlined,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Settings",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
      drawer: CustomDrawr(),
      // drawer: Drawer(
      //   elevation: 16.0,
      //   backgroundColor: Colors.white,
      //   child: ListView(
      //     padding: EdgeInsets.zero,
      //     children: [
      //       UserAccountsDrawerHeader(
      //         decoration: BoxDecoration(color: AppColors.primary),

      //         accountName: Text(
      //           "Fahad Riaz",
      //           style: TextStyle(fontWeight: FontWeight.bold),
      //         ),

      //         accountEmail: Text("fahad@gmail.com"),

      //         currentAccountPicture: CircleAvatar(
      //           backgroundColor: Colors.white,
      //           child: Icon(Icons.person, size: 40, color: AppColors.primary),
      //         ),
      //       ),
      //       SizedBox(height: 8),

      //       Card(
      //         elevation: 2.0,
      //         child: ListTile(
      //           leading: Icon(Icons.home),
      //           title: Text('Home'),
      //           onTap: () {
      //             Get.offAll(() => Dashboard());
      //           },
      //         ),
      //       ),
      //       Card(
      //         elevation: 2.0,
      //         child: ListTile(
      //           leading: Icon(Icons.people),
      //           title: Text('Contacts'),
      //           onTap: () {
      //             Get.to(() => ContactScreen());
      //           },
      //         ),
      //       ),
      //       Card(
      //         elevation: 2.0,
      //         child: ListTile(
      //           leading: Icon(Icons.person),
      //           title: Text('Profile'),
      //           onTap: () {
      //             Get.to(() => ProfileScreen());
      //           },
      //         ),
      //       ),
      //       Card(
      //         elevation: 2.0,
      //         child: ListTile(
      //           leading: Icon(Icons.settings),
      //           title: Text('Settings'),
      //           onTap: () {
      //             Get.to(() => SettingsScreen());
      //             // Navigator.pop(context);
      //           },
      //         ),
      //       ),
      //       SizedBox(height: 8),
      //       Divider(indent: 15, endIndent: 15),
      //       SizedBox(height: 5),
      //       Card(
      //         elevation: 2.0,
      //         child: ListTile(
      //           leading: Icon(Icons.logout, color: Colors.red),
      //           title: Text('Logout', style: TextStyle(color: Colors.red)),
      //           onTap: () {
      //             ctrl.logout();
      //           },
      //         ),
      //       ),
      //     ],
      //   ),
      // ),

      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
              child: TextFormField(
                decoration: InputDecoration(
                  hintText: 'Search chats...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Colors.grey.shade100,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 5),

            Expanded(
              child: StreamBuilder(stream: firestore, builder: (context,snapshot){
               if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
               if (snapshot.hasError) {
                    return const Center(child: Text("Some Error Occured"));
                  }
              if ( snapshot.hasData){
                final data = snapshot.data!.docs;
                 return ListView.builder(
                  itemCount:data.length ,
                  itemBuilder: (context,index){
                    return Card(
                      elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                      
                        leading: CircleAvatar(
                          radius: 27,
                          backgroundColor: AppColors.primary,
                          child: Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 30,
                          ),
                          // backgroundImage: AssetImage('assets/images/user_avatar.png'),
                        ),
                        title: Text( 
                          data[index]['name'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          'Last message from ${data[index]['name'] }',
                          maxLines: 1,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                        trailing: Text(
                          '12:34 PM',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onTap: () {
                          Get.to(() => Chatscreen(
                                  uid: data[index].id,
                                  name: data[index]['name'],
                                  email: data[index]['email'],
                                ));
                        },
                      ),
                    );
                    
                 });
              }

                 return const Center(child: Text("No Data Found"));



              }),
              // ListView.builder(
              //   itemCount: 20,
              //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              //   itemBuilder: (context, index) {
              //     return Card(
              //       elevation: 0,
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(15),
              //       ),
              //       child: ListTile(
              //         contentPadding: const EdgeInsets.symmetric(
              //           horizontal: 12,
              //           vertical: 5,
              //         ),

              //         leading: CircleAvatar(
              //           radius: 27,
              //           backgroundColor: AppColors.primary,
              //           child: Icon(
              //             Icons.person,
              //             color: Colors.white,
              //             size: 30,
              //           ),
              //           // backgroundImage: AssetImage('assets/images/user_avatar.png'),
              //         ),
              //         title: Text(
              //           'User ${index + 1}',
              //           style: const TextStyle(
              //             fontWeight: FontWeight.bold,
              //             fontSize: 16,
              //           ),
              //         ),
              //         subtitle: Text(
              //           'Last message from User ${index + 1}',
              //           style: TextStyle(
              //             color: Colors.grey.shade600,
              //             fontSize: 14,
              //           ),
              //         ),
              //         trailing: Text(
              //           '12:34 PM',
              //           style: TextStyle(
              //             color: AppColors.primary,
              //             fontSize: 11,
              //             fontWeight: FontWeight.w500,
              //           ),
              //         ),
              //         onTap: () {
              //           Get.to(() => Chatscreen());
              //         },
              //       ),
              //     );
              //   },
              // ),
            ),
          ],
        ),
      ),
    );
  }
}
