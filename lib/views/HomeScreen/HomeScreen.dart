import 'package:chatflow/Controllers/homectrl/homectrl.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:chatflow/views/ChatScreen/ChatScreen.dart';
import 'package:chatflow/views/ContactScreen/ContactScreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Homescreen extends StatelessWidget {
  Homescreen({super.key});

  final Homectrl ctrl = Get.put(Homectrl());

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(context),

        Expanded(
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.divider.withOpacity(0.65),
                      ),
                    ),
                    child: TextFormField(
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 14,
                      ),
                      cursorColor: AppColors.accent,
                      onChanged: (val) {
                        ctrl.setSearchQuery(val);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search chats...',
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

                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: ctrl.getChatsStream(),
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
                        return _errorWidget();
                      }

                      final chatDocs = snapshot.data?.docs ?? [];
                      final currentUid = ctrl.myUid;

                      // Sort chats by lastTime descending
                      final sortedDocs =
                          List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(
                            chatDocs,
                          );
                      sortedDocs.sort((a, b) {
                        final aTime = a.data()['lastTime'] as Timestamp?;
                        final bTime = b.data()['lastTime'] as Timestamp?;
                        if (aTime == null && bTime == null) return 0;
                        if (aTime == null) return 1;
                        if (bTime == null) return -1;
                        return bTime.compareTo(aTime);
                      });

                      // Filter valid chats that are between current user and another user
                      final validChatItems = <Map<String, dynamic>>[];

                      for (var doc in sortedDocs) {
                        final data = doc.data();
                        final participants =
                            (data['participants'] as List?)?.cast<String>() ??
                            [];
                        final otherUid = participants.firstWhere(
                          (id) => id != currentUid,
                          orElse: () => '',
                        );

                        // Exclude chats without another user or self-chat
                        if (otherUid.isEmpty || otherUid == currentUid) continue;

                        final lastMsg = (data['lastMessage'] ?? '').toString();
                        // Ignore empty chats with no messages
                        if (lastMsg.isEmpty && data['lastTime'] == null) {
                          continue;
                        }

                        validChatItems.add({
                          'chatId': doc.id,
                          'otherUid': otherUid,
                          'lastMessage': lastMsg,
                          'lastTime': data['lastTime'] as Timestamp?,
                          'lastSenderId':
                              (data['lastSenderId'] ?? '').toString(),
                        });
                      }

                      return Obx(() {
                        final query = ctrl.searchQuery.value.trim().toLowerCase();
                        final displayedItems = validChatItems.where((item) {
                          if (query.isEmpty) return true;
                          final otherUid = item['otherUid'] as String;
                          final userData = ctrl.allUsers[otherUid];
                          final name = (userData?['name'] ?? '')
                              .toString()
                              .toLowerCase();
                          final lastMessage = (item['lastMessage'] as String)
                              .toLowerCase();
                          return name.contains(query) ||
                              lastMessage.contains(query);
                        }).toList();

                        if (displayedItems.isEmpty) {
                          return _emptyWidget();
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 110),
                          itemCount: displayedItems.length,
                          itemBuilder: (context, index) {
                            final item = displayedItems[index];
                            final otherUid = item['otherUid'] as String;
                            final lastSenderId =
                                item['lastSenderId'] as String;
                            final rawLastMsg = item['lastMessage'] as String;
                            final lastTime = item['lastTime'] as Timestamp?;

                            final isMe = lastSenderId == currentUid;
                            final prefix =
                                (isMe &&
                                    rawLastMsg.isNotEmpty &&
                                    !rawLastMsg.startsWith('You: '))
                                ? 'You: '
                                : '';
                            final displayLastMsg = rawLastMsg.isNotEmpty
                                ? '$prefix$rawLastMsg'
                                : 'No messages';

                            final timeStr = ctrl.formatTimeForChat(lastTime);

                            return Obx(() {
                              final userData = ctrl.allUsers[otherUid];
                              final name = userData?['name'] ?? 'User';
                              final email = userData?['email'] ?? '';
                              final profileImage =
                                  userData?['profileImage'] as String?;

                              return StreamBuilder<int>(
                                stream: ctrl.getUnreadCountStream(otherUid),
                                builder: (context, unreadSnapshot) {
                                  final unreadCount = unreadSnapshot.data ?? 0;

                                  return _chatTile(
                                    name: name,
                                    profileImage: profileImage,
                                    lastMessage: displayLastMsg,
                                    time: timeStr,
                                    unreadCount: unreadCount,
                                    onTap: () async {
                                      await ctrl.markMessagesAsRead(otherUid);

                                      Get.to(
                                        () => Chatscreen(
                                          otherUid: otherUid,
                                          name: name,
                                          email: email,
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            });
                          },
                        );
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.only(left: 8, right: 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFF241B4B)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Builder(
              builder: (context) {
                return IconButton(
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                  icon: const Icon(Icons.menu_rounded, color: Colors.white),
                );
              },
            ),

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

            const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "ChatFlow",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  "Messages",
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),

            const Spacer(),

            IconButton(
              onPressed: () {
                // Handle camera action
              },
              icon: const Icon(
                Icons.camera_alt_outlined,
                color: Colors.white,
                size: 21,
              ),
            ),

            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 10,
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
                _menuItem('new_group', Icons.group_add_rounded, 'New Group'),
                _menuItem(
                  'new_community',
                  Icons.groups_rounded,
                  'New Community',
                ),
                _menuItem(
                  'starred',
                  Icons.star_border_rounded,
                  'Starred Messages',
                ),
                _menuItem(
                  'linked_devices',
                  Icons.devices_rounded,
                  'Linked Devices',
                ),
                const PopupMenuDivider(),
                _menuItem('settings', Icons.settings_outlined, 'Settings'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String value, IconData icon, String title) {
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

  Widget _chatTile({
    required String name,
    String? profileImage,
    required String lastMessage,
    required String time,
    required int unreadCount,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: unreadCount > 0 ? AppColors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        border: unreadCount > 0
            ? Border.all(color: AppColors.secondary.withOpacity(0.08))
            : null,
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        leading: Container(
          width: 54,
          height: 54,
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [AppColors.secondary, AppColors.accent],
            ),
          ),
          child: CircleAvatar(
            backgroundColor: AppColors.card,
            backgroundImage: (profileImage != null && profileImage.isNotEmpty)
                ? NetworkImage(profileImage)
                : null,
            child: (profileImage == null || profileImage.isEmpty)
                ? const Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.text,
                    size: 26,
                  )
                : null,
          ),
        ),
        title: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.text,
            fontWeight: unreadCount > 0 ? FontWeight.w700 : FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            lastMessage,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: unreadCount > 0
                  ? AppColors.textSecondary
                  : AppColors.textMuted,
              fontSize: 13,
            ),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              time,
              style: TextStyle(
                color: unreadCount > 0 ? AppColors.accent : AppColors.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (unreadCount > 0)
              Container(
                margin: const EdgeInsets.only(top: 6),
                constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  unreadCount > 99 ? '99+' : unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _emptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppColors.secondary,
              size: 38,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            "No conversations yet",
            style: TextStyle(
              color: AppColors.text,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Start a new conversation",
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _errorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            "Something went wrong",
            style: TextStyle(
              color: AppColors.text,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
