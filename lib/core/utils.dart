import 'package:cloud_firestore/cloud_firestore.dart';

/// Pure helpers (unit-tested).
class FlowUtils {
  static String directChatId(String a, String b) {
    final ids = [a, b]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  static String timeOfDay(DateTime t) {
    final h12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h12:$m ${t.hour >= 12 ? 'PM' : 'AM'}';
  }

  static String chatListTime(DateTime? t, {DateTime? now}) {
    if (t == null) return '';
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final day = DateTime(t.year, t.month, t.day);
    if (day == today) return timeOfDay(t);
    if (day == today.subtract(const Duration(days: 1))) return 'Yesterday';
    if (today.difference(day).inDays < 7) {
      const days = [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ];
      return days[t.weekday - 1];
    }
    return '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')}/${t.year}';
  }

  static String dateSeparator(DateTime t, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final day = DateTime(t.year, t.month, t.day);
    if (day == today) return 'Today';
    if (day == today.subtract(const Duration(days: 1))) return 'Yesterday';
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${t.day} ${months[t.month - 1]} ${t.year}';
  }

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String lastSeenText({
    required bool online,
    required DateTime? lastSeen,
    required bool privacyAllows,
    DateTime? now,
  }) {
    if (!privacyAllows) return '';
    if (online) return 'online';
    if (lastSeen == null) return '';
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final day = DateTime(lastSeen.year, lastSeen.month, lastSeen.day);
    if (day == today) return 'last seen today at ${timeOfDay(lastSeen)}';
    if (day == today.subtract(const Duration(days: 1))) {
      return 'last seen yesterday at ${timeOfDay(lastSeen)}';
    }
    return 'last seen ${chatListTime(lastSeen, now: n)}';
  }

  static String durationText(int seconds) {
    final m = seconds ~/ 60;
    final s = (seconds % 60).toString().padLeft(2, '0');
    if (m >= 60) {
      return '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}:$s';
    }
    return '$m:$s';
  }

  static String previewForType(String type, String text) {
    switch (type) {
      case 'image':
        return text.isEmpty ? '📷 Photo' : '📷 $text';
      case 'video':
        return text.isEmpty ? '🎥 Video' : '🎥 $text';
      case 'voice':
        return '🎙️ Voice message';
      case 'document':
        return text.isEmpty ? '📄 Document' : '📄 $text';
      case 'poll':
        return '📊 Poll: $text';
      default:
        return text;
    }
  }
}

enum TickState { sent, delivered, read }

/// WhatsApp-style ticks. Read receipts privacy caps the state at delivered.
TickState tickState({
  required bool isRead,
  required List<dynamic> readBy,
  required List<dynamic> deliveredTo,
  required String otherUid,
  required bool readReceiptsAllowed,
  bool isGroup = false,
  List<String> participants = const [],
  required String myUid,
}) {
  final others = isGroup
      ? participants.where((p) => p != myUid).toList()
      : [otherUid];
  final allRead =
      others.isNotEmpty && others.every((o) => readBy.contains(o)) ||
      (isRead && !isGroup);
  if (allRead && readReceiptsAllowed) return TickState.read;
  final anyDelivered = others.any((o) => deliveredTo.contains(o)) || allRead;
  if (anyDelivered) return TickState.delivered;
  return TickState.sent;
}

/// Call signalling lifecycle.
enum CallStatus { ringing, accepted, rejected, ended, missed, busy, unknown }

CallStatus callStatusFrom(String? s) {
  switch (s) {
    case 'ringing':
      return CallStatus.ringing;
    case 'accepted':
      return CallStatus.accepted;
    case 'rejected':
      return CallStatus.rejected;
    case 'ended':
      return CallStatus.ended;
    case 'missed':
      return CallStatus.missed;
    case 'busy':
      return CallStatus.busy;
    default:
      return CallStatus.unknown;
  }
}

bool isCallActive(CallStatus s) =>
    s == CallStatus.ringing || s == CallStatus.accepted;

/// A ringing call older than this is treated as missed.
bool isRingingExpired(DateTime? createdAt, {DateTime? now}) {
  if (createdAt == null) return false;
  final n = now ?? DateTime.now();
  return n.difference(createdAt).inSeconds > 60;
}

DateTime? tsToDate(dynamic v) {
  if (v is Timestamp) return v.toDate();
  if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
  return null;
}
