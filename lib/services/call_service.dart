import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';

import '../core/config.dart';
import '../core/widgets.dart';
import '../models/models.dart';

class LiveKitConnection {
  final String serverUrl;
  final String token;
  const LiveKitConnection(this.serverUrl, this.token);
}

/// Firestore signalling + LiveKit token fetching.
/// The LiveKit API secret NEVER ships in the app: tokens come from either
/// (a) the LiveKit Cloud development token server, or
/// (b) your own production token endpoint (see server/).
class CallService {
  static FirebaseFirestore get db => FirebaseFirestore.instance;
  static String get myUid => FirebaseAuth.instance.currentUser?.uid ?? '';

  static DocumentReference<Map<String, dynamic>> callDoc(String id) =>
      db.collection('calls').doc(id);

  static Stream<CallRecord?> callStream(String id) => callDoc(
    id,
  ).snapshots().map((d) => d.exists ? CallRecord(d.id, d.data()!) : null);

  static Stream<List<CallRecord>> historyStream() {
    return db
        .collection('calls')
        .where('participants', arrayContains: myUid)
        .snapshots()
        .map((s) {
          final list = s.docs.map((d) => CallRecord(d.id, d.data())).toList();
          list.sort(
            (a, b) => (b.createdAt?.millisecondsSinceEpoch ?? 0).compareTo(
              a.createdAt?.millisecondsSinceEpoch ?? 0,
            ),
          );
          return list;
        });
  }

  /// Returns the new call id, or null if calls are not configured.
  static Future<String?> startCall({
    required String callerName,
    required String callerPhoto,
    required List<String> participantUids,
    required String calleeName,
    required String calleePhoto,
    required bool video,
    bool isGroup = false,
    String groupName = '',
  }) async {
    if (!AppConfig.livekitReady) {
      flowSnack('Calls setup needed', AppConfig.livekitSetupHint, error: true);
      return null;
    }
    final granted = await requestCallPermissions(video: video);
    if (!granted) {
      flowSnack(
        'Permission needed',
        'Allow microphone${video ? ' and camera' : ''} permission to make calls.',
        error: true,
      );
      return null;
    }
    final ref = db.collection('calls').doc();
    final participants = [myUid, ...participantUids.where((u) => u != myUid)];
    await ref.set({
      'callerId': myUid,
      'calleeId': participantUids.isEmpty ? '' : participantUids.first,
      'participants': participants,
      'callerName': callerName,
      'callerPhoto': callerPhoto,
      'calleeName': calleeName,
      'calleePhoto': calleePhoto,
      'type': video ? 'video' : 'audio',
      'isGroup': isGroup,
      'groupName': groupName,
      'roomName': 'chatflow_${ref.id}',
      'status': 'ringing',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  static Future<bool> requestCallPermissions({required bool video}) async {
    try {
      final statuses = await [
        Permission.microphone,
        if (video) Permission.camera,
        // bluetoothConnect has no web implementation and throws there,
        // which used to kill web calls before they even started.
        if (!kIsWeb) Permission.bluetoothConnect,
      ].request();
      final mic = statuses[Permission.microphone];
      final cam = statuses[Permission.camera];
      final micOk = mic == null || mic.isGranted || mic.isLimited;
      final camOk = !video || cam == null || cam.isGranted || cam.isLimited;
      // On web/desktop permission_handler may report unsupported; LiveKit /
      // browser will prompt itself, so don't hard-block there.
      return micOk && camOk;
    } catch (_) {
      // Permission plugin unavailable (web): let the browser prompt via
      // getUserMedia when LiveKit enables mic/camera instead of blocking.
      if (kIsWeb) return true;
      rethrow;
    }
  }

  /// Transactional status transitions so accept/reject/timeout races
  /// cannot overwrite each other (first terminal transition wins).
  static Future<void> setStatus(String callId, String status) async {
    const allowed = <String, List<String>>{
      'ringing': ['accepted', 'rejected', 'missed', 'busy', 'ended'],
      'accepted': ['ended'],
    };
    try {
      await db.runTransaction((tx) async {
        final ref = callDoc(callId);
        final snap = await tx.get(ref);
        if (!snap.exists) return;
        final current = (snap.data()?['status'] ?? '') as String;
        if (current == status) return;
        if (!(allowed[current]?.contains(status) ?? false)) return;
        final data = <String, dynamic>{'status': status};
        if (status == 'accepted') {
          data['startedAt'] = FieldValue.serverTimestamp();
        }
        if (status != 'accepted') {
          data['endedAt'] = FieldValue.serverTimestamp();
        }
        tx.update(ref, data);
      });
    } catch (_) {}
  }

  /// Fetch a LiveKit connection (server URL + participant token).
  static Future<LiveKitConnection> fetchConnection({
    required String roomName,
    required String participantName,
  }) async {
    // LiveKit identity must be unique per participant: two users (or the
    // same user in two tabs) joining with the same display name kick each
    // other out of the room. Suffix the uid so identity is always unique.
    // Unique per JOIN, not just per user: the same account signed in on
    // laptop + mobile (or two tabs) must not kick itself out of the room
    // with a duplicate-identity disconnect.
    final uniqueName =
        '$participantName ($myUid-${DateTime.now().millisecondsSinceEpoch})';
    if (AppConfig.livekitTokenEndpoint.isNotEmpty) {
      final idToken =
          await FirebaseAuth.instance.currentUser?.getIdToken() ?? '';
      final res = await http
          .post(
            Uri.parse(AppConfig.livekitTokenEndpoint),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $idToken',
            },
            body: jsonEncode({
              'room': roomName,
              'identity': myUid,
              'name': uniqueName,
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception('Token server error (${res.statusCode})');
      }
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      return LiveKitConnection(
        (json['serverUrl'] ?? json['url'] ?? '') as String,
        (json['participantToken'] ?? json['token'] ?? '') as String,
      );
    }
    if (AppConfig.livekitTokenServerId.isNotEmpty) {
      // LiveKit Cloud development token server (sandbox). Testing only.
      final res = await http
          .post(
            Uri.parse(
              'https://cloud-api.livekit.io/api/sandbox/connection-details',
            ),
            headers: {
              'Content-Type': 'application/json',
              'X-Sandbox-ID': AppConfig.livekitTokenServerId,
            },
            body: jsonEncode({
              'room_name': roomName,
              'participant_name': uniqueName,
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception(
          'LiveKit token server error (${res.statusCode}). Check the token server ID and that the development token server is enabled.',
        );
      }
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      return LiveKitConnection(
        (json['serverUrl'] ?? '') as String,
        (json['participantToken'] ?? '') as String,
      );
    }
    throw Exception(AppConfig.livekitSetupHint);
  }
}
