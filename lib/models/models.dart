import '../core/utils.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String photo;
  final String about;
  final bool online;
  final DateTime? lastSeen;
  final Map<String, dynamic> privacy;
  final bool notifications;

  const AppUser({
    required this.uid,
    this.name = '',
    this.email = '',
    this.photo = '',
    this.about = '',
    this.online = false,
    this.lastSeen,
    this.privacy = const {},
    this.notifications = true,
  });

  factory AppUser.fromMap(String uid, Map<String, dynamic>? d) {
    d ??= const {};
    return AppUser(
      uid: uid,
      name: (d['name'] ?? '') as String,
      email: (d['email'] ?? '') as String,
      photo: (d['profileImage'] ?? '') as String,
      about: (d['about'] ?? 'Hey there! I am using ChatFlow.') as String,
      online: d['isOnline'] == true,
      lastSeen: tsToDate(d['lastSeen']),
      privacy: Map<String, dynamic>.from(d['privacy'] as Map? ?? const {}),
      notifications: d['notifications'] != false,
    );
  }

  bool privacyFlag(String key) => privacy[key] != false;
  String get displayName => name.isEmpty ? 'ChatFlow user' : name;
  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

/// Where a chat screen points: a direct chat or a group.
class ChatTarget {
  final String chatId;
  final String? otherUid; // null for groups
  final bool isGroup;
  const ChatTarget({required this.chatId, this.otherUid, this.isGroup = false});

  factory ChatTarget.direct(String myUid, String otherUid) => ChatTarget(
    chatId: FlowUtils.directChatId(myUid, otherUid),
    otherUid: otherUid,
  );

  @override
  bool operator ==(Object other) =>
      other is ChatTarget && other.chatId == chatId;
  @override
  int get hashCode => chatId.hashCode;
}

class ChatSummary {
  final String chatId;
  final Map<String, dynamic> data;
  const ChatSummary(this.chatId, this.data);

  bool get isGroup => data['isGroup'] == true;
  int get disappearHours => (data['disappearHours'] as num?)?.toInt() ?? 0;
  List<String> get participants =>
      List<String>.from(data['participants'] as List? ?? const []);
  String get lastMessage => (data['lastMessage'] ?? '') as String;
  String get lastMsgType => (data['lastMsgType'] ?? 'text') as String;
  String get lastSenderId => (data['lastSenderId'] ?? '') as String;
  DateTime? get lastTime => tsToDate(data['lastTime']);
  String get groupName => (data['groupName'] ?? 'Group') as String;
  String get groupPhoto => (data['groupPhoto'] ?? '') as String;
  List<String> get admins =>
      List<String>.from(data['admins'] as List? ?? const []);

  String otherUid(String myUid) =>
      participants.firstWhere((p) => p != myUid, orElse: () => '');

  int unreadFor(String myUid) {
    final map = data['unreadCounts'] as Map?;
    final v = map?[myUid];
    return v is int ? v : 0;
  }

  bool _flag(String key, String uid) =>
      (data[key] as List? ?? const []).contains(uid);
  bool pinnedFor(String uid) => _flag('pinnedBy', uid);
  bool archivedFor(String uid) => _flag('archivedBy', uid);
  bool mutedFor(String uid) => _flag('mutedBy', uid);

  bool deletedFor(String uid) {
    final map = data['deletedFor'] as Map?;
    final at = tsToDate(map?[uid]);
    if (at == null) return false;
    final lt = lastTime;
    return lt == null || !lt.isAfter(at);
  }

  /// Uids currently typing (timestamp within last 6 seconds).
  List<String> typingUids(String myUid) {
    final map = data['typing'] as Map? ?? const {};
    final now = DateTime.now().millisecondsSinceEpoch;
    return map.entries
        .where(
          (e) =>
              e.key != myUid && e.value is int && now - (e.value as int) < 6000,
        )
        .map((e) => e.key as String)
        .toList();
  }
}

class Message {
  final String id;
  final Map<String, dynamic> data;
  const Message(this.id, this.data);

  String get text => (data['text'] ?? '') as String;
  String get type => (data['type'] ?? 'text') as String;
  String get senderId =>
      (data['senderId'] ?? data['sender id'] ?? '') as String;
  String get senderName => (data['senderName'] ?? '') as String;
  String get fileUrl => (data['fileUrl'] ?? '') as String;
  String get fileName => (data['fileName'] ?? '') as String;
  int get durationSec => (data['durationSec'] as num?)?.toInt() ?? 0;
  DateTime? get time => tsToDate(data['time']);
  bool get isRead => data['isRead'] == true;
  List<dynamic> get readBy => data['readBy'] as List? ?? const [];
  List<dynamic> get deliveredTo => data['deliveredTo'] as List? ?? const [];
  Map<String, dynamic> get reactions =>
      Map<String, dynamic>.from(data['reactions'] as Map? ?? const {});
  Map<String, dynamic>? get replyTo => data['replyTo'] == null
      ? null
      : Map<String, dynamic>.from(data['replyTo'] as Map);
  bool get edited => data['edited'] == true;
  bool get deletedForEveryone => data['deletedForEveryone'] == true;
  bool get forwarded => data['forwarded'] == true;
  bool deletedFor(String uid) =>
      (data['deletedFor'] as List? ?? const []).contains(uid);
  bool starredBy(String uid) =>
      (data['starredBy'] as List? ?? const []).contains(uid);
  List<String> get pollOptions =>
      List<String>.from(data['pollOptions'] as List? ?? const []);
  Map<String, dynamic> get pollVotes =>
      Map<String, dynamic>.from(data['pollVotes'] as Map? ?? const {});
  DateTime? get expiresAt => tsToDate(data['expiresAt']);
  bool get expired => expiresAt != null && expiresAt!.isBefore(DateTime.now());
}

class StatusItem {
  final String id;
  final Map<String, dynamic> data;
  const StatusItem(this.id, this.data);
  String get uid => (data['uid'] ?? '') as String;
  String get name => (data['name'] ?? '') as String;
  String get photo => (data['photo'] ?? '') as String;
  String get type => (data['type'] ?? 'text') as String;
  String get text => (data['text'] ?? '') as String;
  String get imageUrl => (data['imageUrl'] ?? '') as String;
  int get bgColor => (data['bgColor'] as num?)?.toInt() ?? 0xFF4F46E5;
  DateTime? get createdAt => tsToDate(data['createdAt']);
  DateTime? get expiresAt => tsToDate(data['expiresAt']);
  List<dynamic> get viewers => data['viewers'] as List? ?? const [];
  bool get expired => expiresAt != null && expiresAt!.isBefore(DateTime.now());
}

class CallRecord {
  final String id;
  final Map<String, dynamic> data;
  const CallRecord(this.id, this.data);
  String get callerId => (data['callerId'] ?? '') as String;
  String get calleeId => (data['calleeId'] ?? '') as String;
  List<String> get participants =>
      List<String>.from(data['participants'] as List? ?? const []);
  String get callerName => (data['callerName'] ?? '') as String;
  String get calleeName => (data['calleeName'] ?? '') as String;
  String get callerPhoto => (data['callerPhoto'] ?? '') as String;
  String get calleePhoto => (data['calleePhoto'] ?? '') as String;
  String get type => (data['type'] ?? 'audio') as String;
  bool get isVideo => type == 'video';
  bool get isGroup => data['isGroup'] == true;
  String get groupName => (data['groupName'] ?? '') as String;
  String get roomName => (data['roomName'] ?? id) as String;
  CallStatus get status => callStatusFrom(data['status'] as String?);
  DateTime? get createdAt => tsToDate(data['createdAt']);
  DateTime? get startedAt => tsToDate(data['startedAt']);
  DateTime? get endedAt => tsToDate(data['endedAt']);
  int get durationSec {
    if (startedAt == null || endedAt == null) return 0;
    return endedAt!.difference(startedAt!).inSeconds;
  }
}
