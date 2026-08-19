import 'package:chatflow/utils/CustomWidgets/custom_Drawr.dart';
import 'package:chatflow/views/ProfileScreen/ProfileScreen.dart';
import 'package:chatflow/views/SettingScreen/SettingScreen.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:chatflow/views/Dashboard/Dashboard.dart';
import 'package:chatflow/views/HomeScreen/HomeScreen.dart';
import 'package:chatflow/views/NewContactScreen/NewContactScreen.dart';
import 'package:chatflow/views/ChatScreen/ChatScreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ContactScreen extends StatelessWidget {
  ContactScreen({super.key});

  final firestore = FirebaseFirestore.instance.collection('users').snapshots();
  final auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          Get.to(() => NewContactScreen());
        },
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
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
              "Connections",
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
              if (value == 'search') {
                print("Search Contacts");
              } else if (value == 'new_contact') {
                print("New Contact");
              } else if (value == 'refresh') {
                print("Refresh Contacts");
              }
            },

            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'search',
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Search",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'new_contact',
                child: Row(
                  children: [
                    Icon(
                      Icons.person_add_alt_1_rounded,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "New Contact",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'refresh',
                child: Row(
                  children: [
                    Icon(
                      Icons.refresh_rounded,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Refresh Contacts",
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

      body: SafeArea(
        child: Column(
          children: [
            // Search
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextFormField(
                decoration: InputDecoration(
                  hintText: "Search contacts...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),

            // New Contact
            Card(
              elevation: 1,
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: const Icon(Icons.person_add, color: Colors.white),
                ),
                title: const Text(
                  "New Contact",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text("Add a new contact"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Get.to(() => NewContactScreen());
                },
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "My Contacts",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // Contacts
            Expanded(
              child: StreamBuilder(
                stream: firestore,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Center(child: Text("Some Error Occured"));
                  }
                  if (snapshot.hasData) {
                    final data = snapshot.data!.docs;
                    return ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (context, index) {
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
                              radius: 25,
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
                              data[index]['email'],
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey,
                            ),
                            onTap: () {
                              Get.to(
                                () => Chatscreen(
                                  uid: data[index].id,
                                  name: data[index]['name'],
                                  email: data[index]['email'],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  }

                  return const Center(child: Text("No Data Found"));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
