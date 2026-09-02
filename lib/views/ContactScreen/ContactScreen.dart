import 'package:chatflow/utils/CustomWidgets/custom_Drawr.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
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
  final RxString searchQuery = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        titleSpacing: 4,

        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.10),
              ),
              child: Image.asset(
                "assets/images/logo.png",
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),

            const SizedBox(width: 11),

            const Text(
              "Connections",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        iconTheme: const IconThemeData(color: Colors.white),

        actions: [
          IconButton(
            onPressed: () {
              // Handle camera action
            },
            icon: const Icon(Icons.camera_alt_outlined, size: 21),
          ),

          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: Colors.white),

            color: AppColors.surface,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),

            elevation: 10,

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
              _menuItem(
                value: 'search',
                icon: Icons.search_rounded,
                title: 'Search',
              ),

              _menuItem(
                value: 'new_contact',
                icon: Icons.person_add_alt_1_rounded,
                title: 'New Contact',
              ),

              _menuItem(
                value: 'refresh',
                icon: Icons.refresh_rounded,
                title: 'Refresh Contacts',
              ),
            ],
          ),
        ],
      ),

      drawer: CustomDrawr(),

      body: Stack(
        children: [
          Column(
            children: [
              // Search field
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.divider.withOpacity(0.65),
                    ),
                  ),
                  child: TextFormField(
                    style: const TextStyle(color: AppColors.text, fontSize: 14),

                    cursorColor: AppColors.accent,

                    onChanged: (val) {
                      searchQuery.value = val;
                    },

                    decoration: InputDecoration(
                      hintText: "Search contacts...",

                      hintStyle: TextStyle(
                        color: AppColors.textMuted.withOpacity(0.85),
                        fontSize: 13,
                      ),

                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.textMuted,
                        size: 21,
                      ),

                      border: InputBorder.none,

                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // New contact card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Material(
                  color: AppColors.secondary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(18),

                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),

                    onTap: () {
                      Get.to(() => NewContactScreen());
                    },

                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),

                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.secondary.withOpacity(0.12),
                        ),
                      ),

                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,

                            decoration: BoxDecoration(
                              color: AppColors.secondary.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),

                            child: const Icon(
                              Icons.person_add_alt_1_rounded,
                              color: AppColors.secondary,
                              size: 24,
                            ),
                          ),

                          const SizedBox(width: 14),

                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "New Contact",
                                  style: TextStyle(
                                    color: AppColors.text,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),

                                SizedBox(height: 4),

                                Text(
                                  "Add someone to your connections",
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Contacts heading
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "My Contacts",
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Contacts list
              Expanded(
                child: StreamBuilder(
                  stream: firestore,

                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.accent,
                          strokeWidth: 2.5,
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          "Something went wrong",
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      );
                    }

                    if (snapshot.hasData) {
                      final currentUid = auth.currentUser?.uid ?? '';
                      final allDocs = snapshot.data!.docs
                          .where((doc) => doc.id != currentUid)
                          .toList();

                      return Obx(() {
                        final query = searchQuery.value.trim().toLowerCase();
                        final docs = allDocs.where((doc) {
                          if (query.isEmpty) return true;
                          final data = doc.data();
                          final name = (data['name'] ?? '')
                              .toString()
                              .toLowerCase();
                          final email = (data['email'] ?? '')
                              .toString()
                              .toLowerCase();
                          final phone = (data['phone number'] ?? data['phone'] ?? '')
                              .toString()
                              .toLowerCase();
                          return name.contains(query) ||
                              email.contains(query) ||
                              phone.contains(query);
                        }).toList();

                        if (docs.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.person_off_rounded,
                                  size: 50,
                                  color: AppColors.textMuted.withOpacity(0.5),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  query.isEmpty
                                      ? "No contacts yet"
                                      : "No contacts found",
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 130),
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final userDoc = docs[index];
                            final userData = userDoc.data();
                            final userId = userDoc.id;
                            final name = (userData['name'] ?? 'User').toString();
                            final email = (userData['email'] ?? '').toString();
                            final profileImage =
                                userData['profileImage'] as String?;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 7),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AppColors.divider.withOpacity(0.55),
                                ),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(18),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () {
                                    Get.to(
                                      () => Chatscreen(
                                        otherUid: userId,
                                        name: name,
                                        email: email,
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 52,
                                          height: 52,
                                          padding: const EdgeInsets.all(2),
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              colors: [
                                                AppColors.secondary,
                                                AppColors.accent,
                                              ],
                                            ),
                                          ),
                                          child: CircleAvatar(
                                            backgroundColor: AppColors.card,
                                            backgroundImage:
                                                (profileImage != null &&
                                                        profileImage.isNotEmpty)
                                                    ? NetworkImage(profileImage)
                                                    : null,
                                            child: (profileImage == null ||
                                                    profileImage.isEmpty)
                                                ? const Icon(
                                                    Icons.person_outline_rounded,
                                                    color: AppColors.text,
                                                    size: 25,
                                                  )
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: AppColors.text,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              Text(
                                                email,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color:
                                                      AppColors.textSecondary,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: AppColors.background,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: const Icon(
                                            Icons.arrow_forward_ios_rounded,
                                            size: 13,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      });
                    }

                    return const Center(child: Text("No Data Found"));
                  },
                ),
              ),
            ],
          ),

          // FAB manually positioned above Dashboard navigation bar
          Positioned(
            right: 20,
            bottom: 95,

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
                    Get.to(() => NewContactScreen());
                  },

                  child: const SizedBox(
                    width: 58,
                    height: 58,

                    child: Icon(
                      Icons.person_add_alt_1_rounded,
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
    );
  }

  PopupMenuItem<String> _menuItem({
    required String value,
    required IconData icon,
    required String title,
  }) {
    return PopupMenuItem<String>(
      value: value,

      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),

          const SizedBox(width: 12),

          Text(
            title,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
