import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/utils.dart';
import '../models/models.dart';

/// All Firestore chat operations. Extends the legacy schema
/// (users, chats/{id}/messages with 'sender id'/'receiver id')
/// without breaking existing chats: new fields are additive and
/// legacy fields are still written.
class ChatService {
  static FirebaseFirestore get db => FirebaseFirestore.instance;
  static String get myUid => FirebaseAuth.instance.currentUser?.uid ?? '';

  static CollectionReference<Map<String, dynamic>> messages(String chatId) =>
      db.collection('chats').doc(chatId).collection('messages');

  static DocumentReference<Map<String, dynamic>> chatDoc(String chatId) =>
      db.collection('chats').doc(chatId);

  static Stream<List<ChatSummary>> chatsStream() {
    return db
        .collection('chats')
        .where('participants', arrayContains: myUid)
        .snapshots()
        .map((s) {
          final list = s.docs.map((d) => ChatSummary(d.id, d.data())).toList();
          list.sort((a, b) {
            final pa = a.pinnedFor(myUid) ? 0 : 1;
            final pb = b.pinnedFor(myUid) ? 0 : 1;
            if (pa != pb) return pa - pb;
            final ta = a.lastTime?.millisecondsSinceEpoch ?? 0;
            final tb = b.lastTime?.millisecondsSinceEpoch ?? 0;
            return tb.compareTo(ta);
          });
          return list;
        });
  }

  static Stream<Map<String, AppUser>> usersStream() {
    return db
        .collection('users')
        .snapshots()
        .map(
          (s) => {
            for (final d in s.docs) d.id: AppUser.fromMap(d.id, d.data()),
          },
        );
  }

  static Stream<AppUser> userStream(String uid) => db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((d) => AppUser.fromMap(uid, d.data()));

  static Future<void> ensureDirectChat(String otherUid) async {
    final id = FlowUtils.directChatId(myUid, otherUid);
    final ref = chatDoc(id);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'chatId': id,
        'participants': [myUid, otherUid],
        'isGroup': false,
        'lastMessage': '',
        'lastTime': FieldValue.serverTimestamp(),
        'lastSenderId': '',
        'lastMsgType': 'text',
        'unreadCounts': {myUid: 0, otherUid: 0},
      });
    }
  }

  /// Send a message (text or media) and update the chat summary atomically-ish.
  static Future<String> sendMessage({
    required ChatTarget target,
    required List<String> participants,
    required String senderName,
    String text = '',
    String type = 'text',
    String fileUrl = '',
    String fileName = '',
    int durationSec = 0,
    Map<String, dynamic>? replyTo,
    bool forwarded = false,
    Map<String, dynamic>? extra,
    int disappearHours = 0,
  }) async {
    final ref = messages(target.chatId).doc();
    final others = participants.where((p) => p != myUid).toList();
    await ref.set({
      'text': text,
      'senderId': myUid,
      'sender id': myUid,
      'senderName': senderName,
      'receiverId': target.otherUid ?? '',
      'receiver id': target.otherUid ?? '',
      'time': FieldValue.serverTimestamp(),
      'type': type,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'durationSec': durationSec,
      'isRead': false,
      'readBy': [myUid],
      'deliveredTo': [myUid],
      'reactions': <String, dynamic>{},
      'replyTo': replyTo,
      'edited': false,
      'deletedFor': <String>[],
      'deletedForEveryone': false,
      'starredBy': <String>[],
      'forwarded': forwarded,
      if (disappearHours > 0)
        'expiresAt': Timestamp.fromDate(
          DateTime.now().add(Duration(hours: disappearHours)),
        ),
      ...?extra,
    });
    final preview = FlowUtils.previewForType(type, text);
    await chatDoc(target.chatId).set({
      'chatId': target.chatId,
      'participants': participants,
      'isGroup': target.isGroup,
      'lastMessage': target.isGroup && senderName.isNotEmpty
          ? '$senderName: $preview'
          : preview,
      'lastTime': FieldValue.serverTimestamp(),
      'lastSenderId': myUid,
      'lastMsgType': type,
      'lastMessageId': ref.id,
      for (final o in others) 'unreadCounts.$o': FieldValue.increment(1),
      'typing.$myUid': 0,
    }, SetOptions(merge: true));
    return ref.id;
  }

  static Future<void> markChatRead(String chatId) async {
    await chatDoc(
      chatId,
    ).set({'unreadCounts.$myUid': 0}, SetOptions(merge: true));
    // Latest incoming messages I have not read yet. (Querying only
    // isRead == false broke group chats: the first reader flipped
    // isRead, so later readers never added themselves to readBy and
    // the sender's blue ticks never completed.)
    final q = await messages(
      chatId,
    ).orderBy('time', descending: true).limit(300).get();
    final batch = db.batch();
    var dirty = false;
    for (final d in q.docs) {
      final data = d.data();
      final sender = data['senderId'] ?? data['sender id'];
      if (sender == myUid) continue;
      final readBy = data['readBy'] as List? ?? const [];
      if (readBy.contains(myUid)) continue;
      batch.update(d.reference, {
        'isRead': true,
        'readBy': FieldValue.arrayUnion([myUid]),
        'deliveredTo': FieldValue.arrayUnion([myUid]),
      });
      dirty = true;
    }
    if (dirty) await batch.commit();
  }

  /// Mark incoming messages as delivered (double tick) as soon as this
  /// device sees the chat, not only the very latest message.
  static Future<void> markDelivered(ChatSummary chat) async {
    if (chat.lastSenderId.isEmpty || chat.lastSenderId == myUid) return;
    try {
      final q = await messages(
        chat.chatId,
      ).orderBy('time', descending: true).limit(100).get();
      final batch = db.batch();
      var dirty = false;
      for (final d in q.docs) {
        final data = d.data();
        final sender = data['senderId'] ?? data['sender id'];
        if (sender == myUid) continue;
        final deliveredTo = data['deliveredTo'] as List? ?? const [];
        if (deliveredTo.contains(myUid)) continue;
        batch.update(d.reference, {
          'deliveredTo': FieldValue.arrayUnion([myUid]),
        });
        dirty = true;
      }
      if (dirty) await batch.commit();
    } catch (_) {}
  }

  static Future<void> setTyping(String chatId, bool typing) async {
    try {
      await chatDoc(chatId).set({
        'typing.$myUid': typing ? DateTime.now().millisecondsSinceEpoch : 0,
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  static Future<void> toggleChatFlag(
    String chatId,
    String field,
    bool on,
  ) async {
    await chatDoc(chatId).set({
      field: on
          ? FieldValue.arrayUnion([myUid])
          : FieldValue.arrayRemove([myUid]),
    }, SetOptions(merge: true));
  }

  static Future<void> deleteChatForMe(String chatId) async {
    await chatDoc(chatId).set({
      'deletedFor.$myUid': FieldValue.serverTimestamp(),
      'unreadCounts.$myUid': 0,
    }, SetOptions(merge: true));
  }

  static Future<void> markChatUnread(String chatId) async {
    await chatDoc(
      chatId,
    ).set({'unreadCounts.$myUid': 1}, SetOptions(merge: true));
  }

  static Future<void> clearChat(String chatId) async {
    final q = await messages(chatId).limit(400).get();
    final batch = db.batch();
    for (final d in q.docs) {
      batch.update(d.reference, {
        'deletedFor': FieldValue.arrayUnion([myUid]),
      });
    }
    await batch.commit();
    await chatDoc(
      chatId,
    ).set({'unreadCounts.$myUid': 0}, SetOptions(merge: true));
  }

  // ---- message actions ----
  static Future<void> react(String chatId, String msgId, String? emoji) async {
    await messages(
      chatId,
    ).doc(msgId).update({'reactions.$myUid': emoji ?? FieldValue.delete()});
  }

  static Future<void> editMessage(
    String chatId,
    String msgId,
    String text,
  ) async {
    await messages(chatId).doc(msgId).update({'text': text, 'edited': true});
  }

  static Future<void> deleteForMe(String chatId, String msgId) async {
    await messages(chatId).doc(msgId).update({
      'deletedFor': FieldValue.arrayUnion([myUid]),
    });
  }

  static Future<void> deleteForEveryone(String chatId, String msgId) async {
    await messages(chatId).doc(msgId).update({
      'deletedForEveryone': true,
      'text': '',
      'fileUrl': '',
    });
  }

  static Future<void> toggleStar(String chatId, String msgId, bool star) async {
    await messages(chatId).doc(msgId).update({
      'starredBy': star
          ? FieldValue.arrayUnion([myUid])
          : FieldValue.arrayRemove([myUid]),
    });
  }

  // ---- groups ----
  static Future<String> createGroup({
    required String name,
    required List<String> memberUids,
    String photo = '',
    String about = '',
  }) async {
    final ref = db.collection('chats').doc();
    final participants = [myUid, ...memberUids.where((u) => u != myUid)];
    await ref.set({
      'chatId': ref.id,
      'participants': participants,
      'isGroup': true,
      'groupName': name,
      'groupPhoto': photo,
      'groupAbout': about,
      'admins': [myUid],
      'createdBy': myUid,
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessage': 'Group created',
      'lastTime': FieldValue.serverTimestamp(),
      'lastSenderId': myUid,
      'lastMsgType': 'text',
      'unreadCounts': {for (final p in participants) p: 0},
    });
    return ref.id;
  }

  // ---- block ----
  static CollectionReference<Map<String, dynamic>> blockedCol() =>
      db.collection('users').doc(myUid).collection('blockedUsers');

  static Future<void> block(String uid) => blockedCol().doc(uid).set({
    'uid': uid,
    'blockedAt': FieldValue.serverTimestamp(),
  });
  static Future<void> unblock(String uid) => blockedCol().doc(uid).delete();
  static Stream<Set<String>> blockedStream() =>
      blockedCol().snapshots().map((s) => s.docs.map((d) => d.id).toSet());
}

extension ChatServiceExtras on ChatService {
  static Future<void> votePoll(String chatId, String msgId, int option) {
    return ChatService.messages(chatId).doc(msgId).set({
      'pollVotes.${ChatService.myUid}': option,
    }, SetOptions(merge: true));
  }

  static Future<void> setDisappearing(String chatId, int hours) {
    return ChatService.chatDoc(
      chatId,
    ).set({'disappearHours': hours}, SetOptions(merge: true));
  }
}
