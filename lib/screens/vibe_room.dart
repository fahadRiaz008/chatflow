import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:livekit_client/livekit_client.dart' hide ConnectionState;

import '../controllers/session_controller.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../services/call_service.dart';
import '../services/chat_service.dart';

/// Vibe Room — ChatFlow's signature feature (Claude plan).
///
/// Every group has a persistent drop-in voice room strip at the top of the
/// chat. No ringing, no call ceremony: tap Join, talk, tap Leave. Presence
/// lives in the chat doc's `vibeRoom` map (members can already write the
/// chat doc, so no extra Firestore rules deploy is needed), voice runs on
/// the existing LiveKit token service in room `vibe_<chatId>`, and the
/// speaking avatar glows coral via LiveKit active-speaker events.
class VibeRoomStrip extends StatefulWidget {
  final String chatId;
  final String groupName;
  const VibeRoomStrip({
    super.key,
    required this.chatId,
    required this.groupName,
  });

  @override
  State<VibeRoomStrip> createState() => _VibeRoomStripState();
}

class _VibeRoomStripState extends State<VibeRoomStrip> {
  final session = Get.find<SessionController>();
  Room? _room;
  EventsListener<RoomEvent>? _listener;
  Timer? _heartbeat;
  bool _joining = false;
  bool _muted = false;
  final Set<String> _speakingUids = {};

  String get myUid => session.myUid;
  bool get _joined => _room != null;

  DocumentReference<Map<String, dynamic>> get _chatDoc =>
      ChatService.chatDoc(widget.chatId);

  Map<String, dynamic> _presence({required bool muted}) => {
    'name': session.myName,
    'photo': session.myPhoto,
    'muted': muted,
    'lastSeen': DateTime.now().millisecondsSinceEpoch,
  };

  Future<void> _writePresence() async {
    try {
      await _chatDoc.update({'vibeRoom.$myUid': _presence(muted: _muted)});
    } catch (_) {}
  }

  Future<void> _clearPresence() async {
    try {
      await _chatDoc.update({'vibeRoom.$myUid': FieldValue.delete()});
    } catch (_) {}
  }

  String _uidFromIdentity(String identity) {
    final open = identity.lastIndexOf('(');
    final close = identity.lastIndexOf(')');
    if (open >= 0 && close > open) return identity.substring(open + 1, close);
    return identity;
  }

  Future<void> _join() async {
    if (_joining || _joined) return;
    setState(() => _joining = true);
    try {
      final granted = await CallService.requestCallPermissions(video: false);
      if (!granted) {
        flowSnack(
          'Permission needed',
          'Allow microphone permission to join the Vibe Room.',
          error: true,
        );
        return;
      }
      final conn = await CallService.fetchConnection(
        roomName: 'vibe_${widget.chatId}',
        participantName: session.myName,
      );
      if (conn.serverUrl.isEmpty || conn.token.isEmpty) {
        throw Exception('Token server returned an empty connection.');
      }
      final room = Room(
        roomOptions: const RoomOptions(
          adaptiveStream: true,
          dynacast: true,
          defaultAudioPublishOptions: AudioPublishOptions(dtx: true),
        ),
      );
      _listener = room.createListener()
        ..on<ActiveSpeakersChangedEvent>((e) {
          if (!mounted) return;
          setState(() {
            _speakingUids
              ..clear()
              ..addAll(e.speakers.map((p) => _uidFromIdentity(p.identity)));
          });
        })
        ..on<RoomDisconnectedEvent>((_) => _leave(silent: true));
      await room.connect(conn.serverUrl, conn.token);
      // Web autoplay policy: unlock remote audio inside the tap gesture.
      try {
        await room.startAudio();
      } catch (_) {}
      await room.localParticipant?.setMicrophoneEnabled(true);
      _room = room;
      _muted = false;
      await _writePresence();
      _heartbeat = Timer.periodic(
        const Duration(seconds: 25),
        (_) => _writePresence(),
      );
      if (mounted) setState(() {});
    } catch (e) {
      flowSnack('Vibe Room', 'Could not join: $e', error: true);
      await _teardown();
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  Future<void> _teardown() async {
    _heartbeat?.cancel();
    _heartbeat = null;
    _speakingUids.clear();
    final room = _room;
    _room = null;
    await _listener?.dispose();
    _listener = null;
    try {
      await room?.disconnect();
    } catch (_) {}
    try {
      await room?.dispose();
    } catch (_) {}
  }

  Future<void> _leave({bool silent = false}) async {
    if (!_joined && _room == null) return;
    await _clearPresence();
    await _teardown();
    if (mounted) setState(() {});
    if (!silent) flowSnack('Vibe Room', 'You left the room.');
  }

  Future<void> _toggleMute() async {
    _muted = !_muted;
    await _room?.localParticipant?.setMicrophoneEnabled(!_muted);
    await _writePresence();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _heartbeat?.cancel();
    if (_joined) {
      _clearPresence();
      _teardown();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _chatDoc.snapshots(),
      builder: (context, snap) {
        final raw = snap.data?.data()?['vibeRoom'];
        final now = DateTime.now().millisecondsSinceEpoch;
        final people =
            <({String uid, String name, String photo, bool muted})>[];
        if (raw is Map) {
          raw.forEach((uid, v) {
            if (v is! Map) return;
            final lastSeen = (v['lastSeen'] as num?)?.toInt() ?? 0;
            // Drop stale presence (tab closed without leaving).
            if (uid != myUid && now - lastSeen > 90000) return;
            people.add((
              uid: '$uid',
              name: (v['name'] ?? 'Member') as String,
              photo: (v['photo'] ?? '') as String,
              muted: v['muted'] == true,
            ));
          });
        }
        people.sort((a, b) => a.name.compareTo(b.name));
        final live = people.isNotEmpty;

        return Container(
          margin: const EdgeInsets.fromLTRB(12, 10, 12, 2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: dark
                  ? const [Color(0xFF251B45), Color(0xFF3B1D6E)]
                  : const [Color(0xFF5B5BFF), Color(0xFF9B6BFF)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: FlowColors.emerald.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: live ? FlowColors.coral : Colors.white54,
                  shape: BoxShape.circle,
                  boxShadow: live
                      ? [
                          BoxShadow(
                            color: FlowColors.coral.withValues(alpha: 0.8),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      live
                          ? 'Vibe Room · ${people.length} inside'
                          : 'Vibe Room',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                    Text(
                      live
                          ? people.map((p) => p.name).join(', ')
                          : 'Drop in and talk — no ringing',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (people.isNotEmpty) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 34.0 + (people.length.clamp(1, 4) - 1) * 22,
                  height: 38,
                  child: Stack(
                    children: [
                      for (var i = 0; i < people.length.clamp(0, 4); i++)
                        Positioned(
                          left: i * 22.0,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _speakingUids.contains(people[i].uid)
                                    ? FlowColors.coral
                                    : Colors.white38,
                                width: _speakingUids.contains(people[i].uid)
                                    ? 2.6
                                    : 1.4,
                              ),
                              boxShadow: _speakingUids.contains(people[i].uid)
                                  ? [
                                      BoxShadow(
                                        color: FlowColors.coral.withValues(
                                          alpha: 0.85,
                                        ),
                                        blurRadius: 12,
                                        spreadRadius: 2,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Stack(
                              children: [
                                FlowAvatar(
                                  name: people[i].name,
                                  photo: people[i].photo,
                                  radius: 16,
                                ),
                                if (people[i].muted)
                                  const Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: CircleAvatar(
                                      radius: 6,
                                      backgroundColor: Colors.black54,
                                      child: Icon(
                                        Icons.mic_off_rounded,
                                        size: 8,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(width: 10),
              if (!_joined)
                FilledButton(
                  onPressed: _joining ? null : _join,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: FlowColors.emeraldDeep,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: _joining
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Join'),
                )
              else ...[
                IconButton(
                  tooltip: _muted ? 'Unmute' : 'Mute',
                  onPressed: _toggleMute,
                  style: IconButton.styleFrom(
                    backgroundColor: _muted ? FlowColors.coral : Colors.white24,
                    foregroundColor: Colors.white,
                  ),
                  icon: Icon(
                    _muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 6),
                FilledButton(
                  onPressed: () => _leave(),
                  style: FilledButton.styleFrom(
                    backgroundColor: FlowColors.coral,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: const Text('Leave'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
