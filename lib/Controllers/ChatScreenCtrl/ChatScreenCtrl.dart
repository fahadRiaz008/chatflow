import 'package:chatflow/utils/Cloudinary_Services/CloudinaryServices.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/state_manager.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';

class Chatscreenctrl extends GetxController {
  final String otherUid;
  final TextEditingController messageCtrl = TextEditingController();
  final RxBool showEmojiPicker = false.obs;

  // Voice Recording Variables
  late AudioRecorder audioRecorder;
  final RxBool isRecording = false.obs;
  final RxString recordingDuration = '0:00'.obs;
  String? recordedFilePath;

  // Online Status Variables
  final RxBool isUserOnline = false.obs;
  final RxString lastSeenText = 'Loading...'.obs;

  Chatscreenctrl(this.otherUid) {
    audioRecorder = AudioRecorder();
    _listenToUserStatus();
    _markMessagesAsReadOnOpen();
  }

  String get myUid => FirebaseAuth.instance.currentUser!.uid;
  String get chatId {
    final ids = [myUid, otherUid]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  CollectionReference<Map<String, dynamic>> get messages => FirebaseFirestore
      .instance
      .collection('chats')
      .doc(chatId)
      .collection('messages');

  Future<void> _updateChatDoc({
    required String lastMessage,
    required String type,
  }) async {
    try {
      await FirebaseFirestore.instance.collection('chats').doc(chatId).set({
        'chatId': chatId,
        'participants': [myUid, otherUid],
        'lastMessage': lastMessage,
        'lastTime': FieldValue.serverTimestamp(),
        'lastSenderId': myUid,
        'lastMsgType': type,
      }, SetOptions(merge: true));
    } catch (e) {
      print("Update Chat Doc Error: $e");
    }
  }

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;

    // Update user as online
    _updateUserStatus(true);

    final trimmed = text.trim();
    messages.add({
      'text': trimmed,
      'sender id': myUid,
      'receiver id': otherUid,
      'time': FieldValue.serverTimestamp(),
      'type': 'text',
      'isRead': false,
    });

    _updateChatDoc(lastMessage: trimmed, type: 'text');
  }

  final ImagePicker picker = ImagePicker();
  XFile? selectedFile;
  String? selectedFileType;

  Future<void> pickFromCamera() async {
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image == null) return;

    selectedFile = image;
    selectedFileType = 'image';

    update();
  }

  Future<void> pickImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image == null) return;

    selectedFile = image;
    selectedFileType = 'image';

    update();
  }

  Future<void> pickVideo() async {
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);

    if (video == null) return;

    selectedFile = video;
    selectedFileType = 'video';

    update();
  }

  Future<void> pickDocument() async {
    try {
      final file = await FilePicker.pickFile(type: FileType.any);
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        print("Selected file is empty");
        return;
      }

      selectedFile = XFile.fromData(bytes, name: file.name);

      selectedFileType = 'document';

      update();
    } catch (e) {
      print("DOCUMENT ERROR: $e");
    }
  }

  void removeAttachment() {
    selectedFile = null;
    selectedFileType = null;

    update();
  }

  Future<void> sendAttachment() async {
    if (selectedFile == null) return;

    try {
      // Update user as online
      _updateUserStatus(true);

      final file = selectedFile!;

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty || selectedFileType == null) {
        print("Attachment has no data or type");
        return;
      }

      final String? url = await Cloudinaryservices().uploadFile(
        fileBytes: bytes,
        fileName: file.name,
        fileType: selectedFileType!,
      );

      if (url == null || url.isEmpty) {
        print("File upload failed");
        return;
      }

      await messages.add({
        'text': messageCtrl.text.trim(),
        'sender id': myUid,
        'receiver id': otherUid,
        'time': FieldValue.serverTimestamp(),
        'type': selectedFileType,
        'fileUrl': url,
        'fileName': file.name,
        'isRead': false,
      });

      String preview = messageCtrl.text.trim();
      if (preview.isEmpty) {
        if (selectedFileType == 'image') {
          preview = '📷 Photo';
        } else if (selectedFileType == 'video') {
          preview = '🎥 Video';
        } else if (selectedFileType == 'document') {
          preview = '📄 Document';
        } else {
          preview = 'Attachment';
        }
      }
      _updateChatDoc(lastMessage: preview, type: selectedFileType ?? 'file');

      // Message clear
      messageCtrl.clear();

      // Attachment clear
      selectedFile = null;
      selectedFileType = null;

      update();

      print("Attachment sent successfully");
    } catch (e) {
      print("SEND ATTACHMENT ERROR: $e");
    }
  }

  Future<void> send() async {
    if (selectedFile != null) {
      await sendAttachment();
    } else {
      if (messageCtrl.text.trim().isEmpty) return;

      sendMessage(messageCtrl.text.trim());

      messageCtrl.clear();
    }
  }

  void toggleEmojiPicker() {
    showEmojiPicker.toggle();
  }

  // ==============================
  // VOICE RECORDING METHODS
  // ==============================
  Future<void> startRecording() async {
    try {
      if (await audioRecorder.hasPermission()) {
        final RecordConfig config = const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        );

        await audioRecorder.start(
          config,
          path: 'chatflow_voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
        );

        isRecording.value = true;
        recordingDuration.value = '0:00';
        _updateRecordingTime();
      } else {
        print("Microphone permission not granted");
      }
    } catch (e) {
      print("Start Recording Error: $e");
    }
  }

  Future<void> stopRecording() async {
    try {
      final path = await audioRecorder.stop();
      isRecording.value = false;
      if (path != null) {
        recordedFilePath = path;
        await sendVoiceNote();
      }
    } catch (e) {
      print("Stop Recording Error: $e");
    }
  }

  Future<void> cancelRecording() async {
    try {
      await audioRecorder.stop();
      isRecording.value = false;
      recordedFilePath = null;
      recordingDuration.value = '0:00';
    } catch (e) {
      print("Cancel Recording Error: $e");
    }
  }

  void _updateRecordingTime() {
    int seconds = 0;
    Future.doWhile(() async {
      if (!isRecording.value) return false;
      seconds++;
      int minutes = seconds ~/ 60;
      int secs = seconds % 60;
      recordingDuration.value = '$minutes:${secs.toString().padLeft(2, '0')}';
      await Future.delayed(const Duration(seconds: 1));
      return true;
    });
  }

  Future<void> sendVoiceNote() async {
    if (recordedFilePath == null) return;

    try {
      // Update user as online
      _updateUserStatus(true);

      final file = XFile(recordedFilePath!);
      final bytes = await file.readAsBytes();

      if (bytes.isEmpty) {
        print("Voice note file is empty");
        return;
      }

      final String? url = await Cloudinaryservices().uploadFile(
        fileBytes: bytes,
        fileName: 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
        fileType: 'voice',
      );

      if (url == null || url.isEmpty) {
        print("Voice note upload failed");
        return;
      }

      await messages.add({
        'text': messageCtrl.text.trim(),
        'sender id': myUid,
        'receiver id': otherUid,
        'time': FieldValue.serverTimestamp(),
        'type': 'voice',
        'fileUrl': url,
        'fileName': 'Voice Message',
        'isRead': false,
      });

      _updateChatDoc(lastMessage: '🎙️ Voice message', type: 'voice');

      messageCtrl.clear();
      recordedFilePath = null;
      recordingDuration.value = '0:00';

      print("Voice note sent successfully");
    } catch (e) {
      print("Send Voice Note Error: $e");
    }
  }

  @override
  void onClose() {
    try {
      audioRecorder.dispose();
    } catch (e) {
      print('Error disposing audioRecorder: $e');
    }
    messageCtrl.dispose();
    super.onClose();
  }

  // ==============================
  // ONLINE STATUS METHODS
  // ==============================
  void _listenToUserStatus() {
    try {
      FirebaseFirestore.instance
          .collection('users')
          .doc(otherUid)
          .snapshots()
          .listen((snapshot) {
            if (snapshot.exists) {
              final data = snapshot.data();
              final isOnline = data?['isOnline'] ?? false;
              final lastSeen = data?['lastSeen'] as Timestamp?;

              isUserOnline.value = isOnline as bool;

              if (isOnline) {
                lastSeenText.value = 'Online';
              } else if (lastSeen != null) {
                lastSeenText.value = _formatLastSeen(lastSeen.toDate());
              } else {
                lastSeenText.value = 'Last seen recently';
              }
            } else {
              lastSeenText.value = 'User not found';
            }
          });
    } catch (e) {
      print("Listen to User Status Error: $e");
      lastSeenText.value = 'Unable to load status';
    }
  }

  String _formatLastSeen(DateTime lastSeenTime) {
    final now = DateTime.now();
    final difference = now.difference(lastSeenTime);

    if (difference.inSeconds < 60) {
      return 'Last seen just now';
    } else if (difference.inMinutes < 60) {
      return 'Last seen ${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return 'Last seen ${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return 'Last seen ${difference.inDays}d ago';
    } else {
      return 'Last seen ${lastSeenTime.day}/${lastSeenTime.month}';
    }
  }

  void _updateUserStatus(bool isOnline) {
    try {
      FirebaseFirestore.instance.collection('users').doc(myUid).update({
        'isOnline': isOnline,
        'lastSeen': isOnline ? DateTime.now() : FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Update User Status Error: $e");
    }
  }

  // Mark messages as read when opening this chat
  Future<void> _markMessagesAsReadOnOpen() async {
    try {
      final query = await messages
          .where('receiver id', isEqualTo: myUid)
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in query.docs) {
        await doc.reference.update({'isRead': true});
      }
    } catch (e) {
      print("Mark Messages as Read on Open Error: $e");
    }
  }

  Widget buildEmojiPicker() {
    return Obx(() {
      return showEmojiPicker.value
          ? SizedBox(
              height: 300,
              child: EmojiPicker(
                textEditingController: messageCtrl,
                onBackspacePressed: () {
                  // Handle backspace
                },
                config: const Config(
                  height: 300,
                  checkPlatformCompatibility: true,
                  emojiViewConfig: EmojiViewConfig(
                    emojiSizeMax: 32,
                    gridPadding: EdgeInsets.zero,
                    recentsLimit: 28,
                    noRecents: Text(
                      'No Recents',
                      style: TextStyle(fontSize: 20, color: Colors.black26),
                    ),
                    loadingIndicator: SizedBox.shrink(),
                  ),
                  skinToneConfig: SkinToneConfig(),
                  categoryViewConfig: CategoryViewConfig(
                    initCategory: Category.RECENT,
                    recentTabBehavior: RecentTabBehavior.RECENT,
                  ),
                  bottomActionBarConfig: BottomActionBarConfig(
                    enabled: true,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
            )
          : const SizedBox.shrink();
    });
  }

  // ==============================
  // POPUP MENU FUNCTIONALITIES
  // ==============================
  void viewContact() {
    // Logic to view contact - will be handled in UI with navigation
    print("View Contact for user: $otherUid");
  }

  void searchMessages() {
    // Logic for search - will be handled in UI with dialog
    print("Search messages in chat");
  }

  void changeChatWallpaper() {
    // Logic for wallpaper - will be handled in UI with dialog
    print("Change chat wallpaper");
  }

  Future<void> clearChatData() async {
    try {
      // Delete all messages in this chat
      final query = await messages.get();
      for (var doc in query.docs) {
        await doc.reference.delete();
      }
      print("Chat cleared successfully");
    } catch (e) {
      print("Clear Chat Error: $e");
    }
  }

  Future<void> blockUserData() async {
    try {
      // Add to blocked users collection
      await FirebaseFirestore.instance
          .collection('users')
          .doc(myUid)
          .collection('blockedUsers')
          .doc(otherUid)
          .set({'uid': otherUid, 'blockedAt': FieldValue.serverTimestamp()});
      print("User blocked successfully");
    } catch (e) {
      print("Block User Error: $e");
    }
  }
}
