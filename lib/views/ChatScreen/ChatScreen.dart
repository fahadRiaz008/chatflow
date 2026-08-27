import 'package:chatflow/Controllers/ChatScreenCtrl/ChatScreenCtrl.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Chatscreen extends StatelessWidget {
  Chatscreen({
    super.key,
    required this.name,
    required this.email,
    required this.otherUid,
  });

  final String otherUid;
  final String name;
  final String email;
  final myUid = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    final Chatscreenctrl ctrl = Get.put(
      Chatscreenctrl(otherUid),
      tag: otherUid,
    );
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white,
              child: Icon(Icons.person),
            ),
            SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Onlineeee",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.video_call),
            onPressed: () {
              // Handle notifications action
            },
          ),
          IconButton(
            icon: Icon(Icons.call),
            onPressed: () {
              // Handle notifications action
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),

            elevation: 8,

            position: PopupMenuPosition.under,

            onSelected: (value) {
              if (value == 'view_contact') {
                print("View Contact");
              } else if (value == 'search') {
                print("Search");
              } else if (value == 'wallpaper') {
                print("Chat Wallpaper");
              } else if (value == 'clear_chat') {
                print("Clear Chat");
              } else if (value == 'block') {
                print("Block User");
              }
            },

            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'view_contact',
                child: Row(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "View Contact",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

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
                value: 'wallpaper',
                child: Row(
                  children: [
                    Icon(
                      Icons.wallpaper_rounded,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Chat Wallpaper",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'clear_chat',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 21,
                      color: Colors.red.shade400,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      "Clear Chat",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.red.shade400,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'block',
                child: Row(
                  children: [
                    Icon(
                      Icons.block_rounded,
                      size: 21,
                      color: Colors.red.shade600,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      "Block",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.red.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 253, 253, 255),
              Color.fromARGB(255, 45, 216, 247),
              Color.fromARGB(255, 45, 216, 247),
              Color.fromARGB(255, 253, 253, 255),
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder(
                stream: ctrl.messages
                    .orderBy('time', descending: false)
                    .snapshots(),
                builder: (context, asyncSnapshot) {
                  if (asyncSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!asyncSnapshot.hasData ||
                      asyncSnapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "No messages yet. Say hi!",
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    );
                  }

                  final docs = asyncSnapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    itemBuilder: (context, index) {
                      final data = docs[index].data();
                      final String messageText = data['text'] ?? '';
                      final String senderId = data['sender id'] ?? '';
                      final dynamic rawTime = data['time'];
                      final String type = data['type'] ?? 'text';
                      final bool isMe = senderId == ctrl.myUid;

                      String formattedTime = '';
                      if (rawTime != null) {
                        DateTime dt;
                        if (rawTime is Timestamp) {
                          dt = rawTime.toDate();
                        } else if (rawTime is DateTime) {
                          dt = rawTime;
                        } else {
                          dt = DateTime.now();
                        }
                        final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
                        final minute = dt.minute.toString().padLeft(2, '0');
                        final period = dt.hour >= 12 ? 'PM' : 'AM';
                        formattedTime = '$hour:$minute $period';
                      }

                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          child: type == 'image'
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.network(
                                    data['imageUrl'],
                                    width: 220,
                                    height: 220,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Card(
                                  color: isMe
                                      ? AppColors.secondary
                                      : AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            messageText,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        if (formattedTime.isNotEmpty)
                                          Text(
                                            formattedTime,
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 10,
                                            ),
                                          ),
                                        if (isMe) ...[
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Icons.done_all,
                                            size: 14,
                                            color: Colors.blueAccent,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: ctrl.messageCtrl,
                      decoration: InputDecoration(
                        hintText: "Type a Massage.....",
                        prefixIcon: IconButton(
                          onPressed: () {
                            ctrl.pickAndSendImage();
                          },
                          icon: const Icon(Icons.add, color: Colors.teal),
                        ),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              onPressed: () {},
                              icon: Icon(
                                Icons.emoji_emotions_outlined,
                                color: AppColors.primary,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                ctrl.sendMessage(ctrl.messageCtrl.text.trim());
                                ctrl.messageCtrl.clear();
                              },
                              icon: Icon(Icons.send, color: AppColors.primary),
                            ),
                          ],
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: const BorderSide(
                            color: Color(0xFF00897B),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  CircleAvatar(
                    backgroundColor: AppColors.secondary,
                    child: Icon(Icons.mic),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
