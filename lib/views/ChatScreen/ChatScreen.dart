import 'package:chatflow/Controllers/ChatScreenCtrl/ChatScreenCtrl.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:chatflow/utils/CustomWidgets/AttachmentPreview.dart';
import 'package:chatflow/utils/CustomWidgets/ChatMessage.dart';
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
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(72),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.primary,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: true,
            iconTheme: const IconThemeData(color: Colors.white),
            titleSpacing: 0,
            title: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.25),
                      width: 1.2,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Obx(
                        () => Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: ctrl.isUserOnline.value
                                    ? Colors.greenAccent
                                    : Colors.white54,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                ctrl.lastSeenText.value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: ctrl.isUserOnline.value
                                      ? Colors.greenAccent
                                      : Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              _appBarButton(icon: Icons.videocam_outlined, onTap: () {}),
              _appBarButton(icon: Icons.call_outlined, onTap: () {}),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: Colors.white,
                  size: 24,
                ),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 12,
                color: AppColors.surface,
                position: PopupMenuPosition.under,
                offset: const Offset(-5, 8),
                onSelected: (value) async {
                  if (value == 'view_contact') {
                    ctrl.viewContact();
                  } else if (value == 'search') {
                    ctrl.searchMessages();
                  } else if (value == 'wallpaper') {
                    ctrl.changeChatWallpaper();
                  } else if (value == 'clear_chat') {
                    _showClearChatDialog(context, ctrl);
                  } else if (value == 'block') {
                    _showBlockDialog(context, ctrl);
                  }
                },
                itemBuilder: (context) => [
                  _popupItem(
                    value: 'view_contact',
                    icon: Icons.person_outline_rounded,
                    title: "View Contact",
                  ),
                  _popupItem(
                    value: 'search',
                    icon: Icons.search_rounded,
                    title: "Search",
                  ),
                  _popupItem(
                    value: 'wallpaper',
                    icon: Icons.wallpaper_outlined,
                    title: "Chat Wallpaper",
                  ),
                  const PopupMenuDivider(),
                  _popupItem(
                    value: 'clear_chat',
                    icon: Icons.delete_outline_rounded,
                    title: "Clear Chat",
                    color: Colors.red.shade400,
                  ),
                  _popupItem(
                    value: 'block',
                    icon: Icons.block_rounded,
                    title: "Block",
                    color: Colors.red.shade600,
                  ),
                ],
              ),
              const SizedBox(width: 5),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background,
                    AppColors.background,
                    AppColors.primary.withOpacity(0.035),
                  ],
                ),
              ),
              child: StreamBuilder(
                stream: ctrl.messages
                    .orderBy('time', descending: false)
                    .snapshots(),
                builder: (context, asyncSnapshot) {
                  if (asyncSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return Center(
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(
                            color: AppColors.divider.withOpacity(0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.3,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    );
                  }

                  if (!asyncSnapshot.hasData ||
                      asyncSnapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 30),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 26,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.divider.withOpacity(0.65),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.035),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary.withOpacity(0.13),
                                    AppColors.secondary.withOpacity(0.10),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Icon(
                                Icons.chat_bubble_outline_rounded,
                                color: AppColors.primary,
                                size: 32,
                              ),
                            ),
                            const SizedBox(height: 15),
                            const Text(
                              "No messages yet",
                              style: TextStyle(
                                color: AppColors.text,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "Say hi and start the conversation",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final docs = asyncSnapshot.data!.docs;

                  return ListView.builder(
                    reverse: false,
                    itemCount: docs.length,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(10, 16, 10, 16),
                    itemBuilder: (context, index) {
                      final data = docs[index].data();

                      final String senderId = data['sender id'] ?? '';

                      final bool isMe = senderId == ctrl.myUid;

                      return ChatMessage(data: data, isMe: isMe);
                    },
                  );
                },
              ),
            ),
          ),
          ctrl.buildEmojiPicker(),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.divider.withOpacity(0.7)),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.045),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  GetBuilder<Chatscreenctrl>(
                    tag: otherUid,
                    builder: (ctrl) {
                      return AttachmentPreview(ctrl: ctrl);
                    },
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: AppColors.divider.withOpacity(0.8),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.025),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextFormField(
                            controller: ctrl.messageCtrl,
                            minLines: 1,
                            maxLines: 5,
                            onChanged: (_) {
                              if (ctrl.showEmojiPicker.value) {
                                ctrl.showEmojiPicker.value = false;
                              }
                            },
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              hintText: ctrl.selectedFile != null
                                  ? "Add a caption..."
                                  : "Type a message...",
                              hintStyle: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 12,
                              ),
                              prefixIcon: IconButton(
                                onPressed: () {
                                  _showAttachmentSheet(context, ctrl);
                                },
                                icon: Icon(
                                  Icons.add_circle_outline_rounded,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                              ),
                              suffixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      ctrl.toggleEmojiPicker();
                                    },
                                    icon: Icon(
                                      Icons.emoji_emotions_outlined,
                                      color: AppColors.secondary,
                                      size: 23,
                                    ),
                                  ),
                                  Container(
                                    width: 38,
                                    height: 38,
                                    margin: const EdgeInsets.only(right: 5),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppColors.primary,
                                          AppColors.secondary,
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      padding: EdgeInsets.zero,
                                      onPressed: () {
                                        ctrl.send();
                                      },
                                      icon: const Icon(
                                        Icons.send_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Obx(() {
                        if (ctrl.isRecording.value) {
                          return GestureDetector(
                            onLongPress: () {
                              ctrl.cancelRecording();
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              height: 52,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.red.shade400,
                                    Colors.red.shade500,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.red.withOpacity(0.18),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  const Icon(
                                    Icons.mic_rounded,
                                    color: Colors.white,
                                    size: 19,
                                  ),
                                  const SizedBox(width: 7),
                                  Obx(
                                    () => Text(
                                      ctrl.recordingDuration.value,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return GestureDetector(
                          onLongPressStart: (_) {
                            ctrl.startRecording();
                          },
                          onLongPressEnd: (_) {
                            ctrl.stopRecording();
                          },
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.primary,
                                  AppColors.secondary,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.22),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.mic_rounded,
                              color: Colors.white,
                              size: 23,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _appBarButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: SizedBox(
          width: 44,
          height: 50,
          child: Icon(icon, color: Colors.white, size: 23),
        ),
      ),
    );
  }

  static PopupMenuItem<String> _popupItem({
    required String value,
    required IconData icon,
    required String title,
    Color? color,
  }) {
    final itemColor = color ?? AppColors.primary;

    return PopupMenuItem<String>(
      value: value,
      height: 52,
      child: Row(
        children: [
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: itemColor.withOpacity(0.09),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: itemColor),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: color ?? AppColors.text,
            ),
          ),
        ],
      ),
    );
  }

  static void _showAttachmentSheet(BuildContext context, Chatscreenctrl ctrl) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 25),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Share",
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _attachmentOption(
                        icon: Icons.camera_alt_rounded,
                        title: "Camera",
                        color: Colors.teal,
                        onTap: () {
                          Navigator.pop(context);
                          ctrl.pickFromCamera();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _attachmentOption(
                        icon: Icons.photo_rounded,
                        title: "Gallery",
                        color: Colors.blue,
                        onTap: () {
                          Navigator.pop(context);
                          ctrl.pickImage();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _attachmentOption(
                        icon: Icons.videocam_rounded,
                        title: "Video",
                        color: Colors.red,
                        onTap: () {
                          Navigator.pop(context);
                          ctrl.pickVideo();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _attachmentOption(
                        icon: Icons.insert_drive_file_rounded,
                        title: "Document",
                        color: Colors.orange,
                        onTap: () {
                          Navigator.pop(context);
                          ctrl.pickDocument();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _attachmentOption({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.13)),
        ),
        child: Column(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _showClearChatDialog(BuildContext context, Chatscreenctrl ctrl) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            "Clear Chat",
            style: TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            "Are you sure you want to clear all messages?",
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: const Text(
                "Cancel",
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                await ctrl.clearChatData();

                if (!ctx.mounted) return;

                Navigator.pop(ctx);

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    content: const Text("Chat cleared successfully"),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: const Text(
                "Clear",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

  static void _showBlockDialog(BuildContext context, Chatscreenctrl ctrl) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            "Block User",
            style: TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            "Are you sure you want to block this user?",
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: const Text(
                "Cancel",
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade500,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                await ctrl.blockUserData();

                if (!ctx.mounted) return;

                Navigator.pop(ctx);

                if (!context.mounted) return;

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: Colors.red.shade500,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    content: const Text("User blocked successfully"),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: const Text(
                "Block",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }
}
