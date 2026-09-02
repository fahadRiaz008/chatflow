import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class Homectrl extends GetxController {
  FirebaseAuth auth = FirebaseAuth.instance;
  final box = GetStorage();
  final firestore = FirebaseFirestore.instance;

  String get myUid => auth.currentUser?.uid ?? '';

  final RxMap<String, Map<String, dynamic>> allUsers =
      <String, Map<String, dynamic>>{}.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    listenToUsers();
    syncExistingChats();
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void listenToUsers() {
    firestore.collection('users').snapshots().listen((snapshot) {
      final map = <String, Map<String, dynamic>>{};
      for (var doc in snapshot.docs) {
        map[doc.id] = doc.data();
      }
      allUsers.assignAll(map);
    }, onError: (e) {
      print("Listen to users error: $e");
    });
  }

  String getChatId(String otherUid) {
    final ids = [myUid, otherUid]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  // Real-time active chats stream
  Stream<QuerySnapshot<Map<String, dynamic>>> getChatsStream() {
    final uid = myUid;
    if (uid.isEmpty) {
      return const Stream.empty();
    }
    return firestore
        .collection('chats')
        .where('participants', arrayContains: uid)
        .snapshots();
  }

  // Real-time unread messages count stream
  Stream<int> getUnreadCountStream(String otherUid) {
    final uid = myUid;
    if (uid.isEmpty || otherUid.isEmpty) return Stream.value(0);
    final chatId = getChatId(otherUid);
    return firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('receiver id', isEqualTo: uid)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Sync existing legacy chats to ensure parent doc has participants
  Future<void> syncExistingChats() async {
    try {
      final currentUid = myUid;
      if (currentUid.isEmpty) return;

      final usersSnapshot = await firestore.collection('users').get();
      for (var userDoc in usersSnapshot.docs) {
        if (userDoc.id == currentUid) continue;
        final otherUid = userDoc.id;
        final chatId = getChatId(otherUid);

        final chatDoc = await firestore.collection('chats').doc(chatId).get();
        final data = chatDoc.data();
        if (!chatDoc.exists || data == null || data['participants'] == null) {
          final msgQuery = await firestore
              .collection('chats')
              .doc(chatId)
              .collection('messages')
              .orderBy('time', descending: true)
              .limit(1)
              .get();

          if (msgQuery.docs.isNotEmpty) {
            final lastMsg = msgQuery.docs.first.data();
            final msgType = lastMsg['type'] ?? 'text';
            final senderId = lastMsg['sender id'] ?? '';
            String display = lastMsg['text'] ?? '';
            if (msgType == 'voice') {
              display = '🎙️ Voice message';
            } else if (msgType == 'image') {
              display = '📷 Photo';
            } else if (msgType == 'video') {
              display = '🎥 Video';
            } else if (msgType == 'document') {
              display = '📄 Document';
            }

            await firestore.collection('chats').doc(chatId).set({
              'chatId': chatId,
              'participants': [currentUid, otherUid],
              'lastMessage': display,
              'lastTime': lastMsg['time'] ?? FieldValue.serverTimestamp(),
              'lastSenderId': senderId,
              'lastMsgType': msgType,
            }, SetOptions(merge: true));
          }
        }
      }
    } catch (e) {
      print("Sync existing chats error: $e");
    }
  }

  // Get last message from chat
  Future<Map<String, dynamic>> getLastMessage(String otherUid) async {
    try {
      final chatId = getChatId(otherUid);
      final query = await firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .orderBy('time', descending: true)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        return {'text': 'No messages yet', 'time': null};
      }

      final lastMsg = query.docs.first;
      final data = lastMsg.data();
      final messageType = data['type'] ?? 'text';
      final senderUid = data['sender id'] ?? '';
      final isMe = senderUid == myUid;

      String displayText = '';
      if (messageType == 'text') {
        displayText = data['text'] ?? 'Message';
      } else if (messageType == 'voice') {
        displayText = '🎙️ Voice message';
      } else if (messageType == 'image') {
        displayText = '📷 Photo';
      } else if (messageType == 'video') {
        displayText = '🎥 Video';
      } else if (messageType == 'document') {
        displayText = '📄 Document';
      }

      final prefix = isMe ? 'You: ' : '';
      return {
        'text': '$prefix$displayText',
        'time': lastMsg['time'] as Timestamp?,
      };
    } catch (e) {
      print("Get Last Message Error: $e");
      return {'text': 'No messages', 'time': null};
    }
  }

  // Get unread message count
  Future<int> getUnreadMessageCount(String otherUid) async {
    try {
      final chatId = getChatId(otherUid);
      final query = await firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .where('receiver id', isEqualTo: myUid)
          .where('isRead', isEqualTo: false)
          .get();

      return query.docs.length;
    } catch (e) {
      print("Get Unread Message Error: $e");
      return 0;
    }
  }

  // Mark all messages as read
  Future<void> markMessagesAsRead(String otherUid) async {
    try {
      final chatId = getChatId(otherUid);
      final query = await firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .where('receiver id', isEqualTo: myUid)
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in query.docs) {
        await doc.reference.update({'isRead': true});
      }
    } catch (e) {
      print("Mark Messages as Read Error: $e");
    }
  }

  // Format time for display
  String formatTimeForChat(Timestamp? timestamp) {
    if (timestamp == null) return '';

    final time = timestamp.toDate();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(time.year, time.month, time.day);

    // Convert to 12-hour format
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final timeStr = '$hour12:$minute $period';

    if (messageDate == today) {
      return timeStr;
    } else if (messageDate == yesterday) {
      return 'Yesterday $timeStr';
    } else {
      return '${time.day}/${time.month}/${time.year} $timeStr';
    }
  }
}
