import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:livekit_client/livekit_client.dart' hide ConnectionState;

import '../controllers/session_controller.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../core/widgets.dart';
import '../models/models.dart';
import '../services/call_service.dart';
import 'chats_tab.dart';

/// Start a call (signalling doc) and open the call room.
Future<void> startCallAndOpen({
  required List<String> participantUids,
  required String calleeName,
  required String calleePhoto,
  required bool video,
  bool isGroup = false,
  String groupName = '',
}) async {
  final session = Get.find<SessionController>();
  final callId = await CallService.startCall(
    callerName: session.myName,
    callerPhoto: session.myPhoto,
    participantUids: participantUids,
    calleeName: calleeName,
    calleePhoto: calleePhoto,
    video: video,
    isGroup: isGroup,
    groupName: groupName,
  );
  if (callId == null) return;
  Get.to(() => CallRoomScreen(callId: callId, isCaller: true));
}

class CallsTab extends StatelessWidget {
  const CallsTab({super.key});
  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Calls',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'New call',
                icon: const Icon(Icons.add_call),
                onPressed: () =>
                    Get.to(() => const ContactsScreen(forCall: true)),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<CallRecord>>(
            stream: CallService.historyStream(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final calls = snap.data ?? const <CallRecord>[];
              if (calls.isEmpty) {
                return EmptyState(
                  icon: Icons.call_rounded,
                  title: 'No calls yet',
                  subtitle:
                      'Start an audio or video call from any chat or contact.',
                  actionLabel: 'New call',
                  onAction: () =>
                      Get.to(() => const ContactsScreen(forCall: true)),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 110),
                itemCount: calls.length,
                itemBuilder: (context, i) {
                  final call = calls[i];
                  final outgoing = call.callerId == session.myUid;
                  final name = call.isGroup
                      ? (call.groupName.isEmpty ? 'Group call' : call.groupName)
                      : (outgoing ? call.calleeName : call.callerName);
                  final photo = outgoing ? call.calleePhoto : call.callerPhoto;
                  final missed =
                      !outgoing &&
                      (call.status == CallStatus.missed ||
                          call.status == CallStatus.ringing);
                  final statusText = switch (call.status) {
                    CallStatus.accepted || CallStatus.ended =>
                      call.durationSec > 0
                          ? FlowUtils.durationText(call.durationSec)
                          : 'Completed',
                    CallStatus.rejected =>
                      outgoing ? 'Declined' : 'You declined',
                    CallStatus.missed => 'Missed',
                    CallStatus.ringing => 'Ringing…',
                    CallStatus.busy => 'Busy',
                    CallStatus.unknown => '',
                  };
                  return SoftReveal(
                    index: i,
                    child: ListTile(
                      leading: FlowAvatar(name: name, photo: photo, radius: 24),
                      title: Text(
                        name,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: missed ? FlowColors.danger : null,
                        ),
                      ),
                      subtitle: Row(
                        children: [
                          Icon(
                            outgoing
                                ? Icons.call_made_rounded
                                : Icons.call_received_rounded,
                            size: 15,
                            color: missed
                                ? FlowColors.danger
                                : FlowColors.emerald,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${FlowUtils.chatListTime(call.createdAt)}'
                              '${call.createdAt != null ? ' · ${FlowUtils.timeOfDay(call.createdAt!)}' : ''}'
                              '${statusText.isEmpty ? '' : ' · $statusText'}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Audio call',
                            icon: const Icon(
                              Icons.call_outlined,
                              color: FlowColors.emeraldDeep,
                            ),
                            onPressed: () => _recall(call, session, false),
                          ),
                          IconButton(
                            tooltip: 'Video call',
                            icon: const Icon(
                              Icons.videocam_outlined,
                              color: FlowColors.emeraldDeep,
                            ),
                            onPressed: () => _recall(call, session, true),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _recall(CallRecord call, SessionController session, bool video) {
    final others = call.participants.where((p) => p != session.myUid).toList();
    if (others.isEmpty) return;
    final outgoing = call.callerId == session.myUid;
    startCallAndOpen(
      participantUids: others,
      calleeName: outgoing ? call.calleeName : call.callerName,
      calleePhoto: outgoing ? call.calleePhoto : call.callerPhoto,
      video: video,
      isGroup: call.isGroup,
      groupName: call.groupName,
    );
  }
}

class IncomingCallScreen extends StatefulWidget {
  final String callId;
  const IncomingCallScreen({super.key, required this.callId});
  @override
  State<IncomingCallScreen> createState() => _IncomingCallScreenState();
}

class _IncomingCallScreenState extends State<IncomingCallScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);
  bool _handled = false;

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _accept(CallRecord call) async {
    if (_handled) return;
    _handled = true;
    final granted = await CallService.requestCallPermissions(
      video: call.isVideo,
    );
    if (!granted) {
      flowSnack(
        'Permission needed',
        'Allow microphone${call.isVideo ? ' and camera' : ''} to answer.',
        error: true,
      );
      _handled = false;
      return;
    }
    await CallService.setStatus(call.id, 'accepted');
    if (!mounted) return;
    Get.off(() => CallRoomScreen(callId: call.id, isCaller: false));
  }

  Future<void> _reject(CallRecord call) async {
    if (_handled) return;
    _handled = true;
    await CallService.setStatus(call.id, 'rejected');
    if (mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1B4B), Color(0xFF4F46E5), Color(0xFF8B5CF6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: FlowWaves(opacity: 0.18)),
            SafeArea(
              child: StreamBuilder<CallRecord?>(
                stream: CallService.callStream(widget.callId),
                builder: (context, snap) {
                  final call = snap.data;
                  if (call == null) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }
                  if (!_handled && call.status != CallStatus.ringing) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && Get.currentRoute.isNotEmpty) Get.back();
                    });
                  }
                  final title = call.isGroup && call.groupName.isNotEmpty
                      ? call.groupName
                      : call.callerName;
                  return Column(
                    children: [
                      const SizedBox(height: 40),
                      Text(
                        call.isGroup
                            ? 'Group ${call.isVideo ? 'video' : 'audio'} call'
                            : 'ChatFlow ${call.isVideo ? 'video' : 'audio'} call',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 26),
                      AnimatedBuilder(
                        animation: _pulse,
                        builder: (_, child) => Container(
                          padding: EdgeInsets.all(10 + _pulse.value * 12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(
                              alpha: 0.14 - _pulse.value * 0.06,
                            ),
                          ),
                          child: child,
                        ),
                        child: FlowAvatar(
                          name: title,
                          photo: call.callerPhoto,
                          radius: 58,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        call.isGroup
                            ? '${call.callerName} is calling…'
                            : 'Incoming call…',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(36, 0, 36, 44),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _roundBtn(
                              icon: Icons.call_end_rounded,
                              color: FlowColors.danger,
                              label: 'Decline',
                              onTap: () => _reject(call),
                            ),
                            _roundBtn(
                              icon: call.isVideo
                                  ? Icons.videocam_rounded
                                  : Icons.call_rounded,
                              color: const Color(0xFF8B5CF6),
                              label: 'Accept',
                              onTap: () => _accept(call),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundBtn({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: color,
          shape: const CircleBorder(),
          elevation: 6,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.white)),
      ],
    );
  }
}

/// LiveKit call room: remote tiles grid, local PiP, controls, timer.
class CallRoomScreen extends StatefulWidget {
  final String callId;
  final bool isCaller;
  const CallRoomScreen({
    super.key,
    required this.callId,
    required this.isCaller,
  });
  @override
  State<CallRoomScreen> createState() => _CallRoomScreenState();
}

class _CallRoomScreenState extends State<CallRoomScreen> {
  Room? _room;
  EventsListener<RoomEvent>? _listener;
  StreamSubscription<CallRecord?>? _callSub;
  CallRecord? _call;
  String _phase = 'Connecting…';
  bool _micOn = true;
  bool _camOn = false;
  bool _speakerOn = false;
  bool _ended = false;
  bool _reconnecting = false;
  Offset _pipOffset = const Offset(0, 0);
  Timer? _timer;
  Timer? _ringTimeout;
  int _elapsed = 0;

  SessionController get session => Get.find<SessionController>();

  @override
  void initState() {
    super.initState();
    _callSub = CallService.callStream(widget.callId).listen(_onCallDoc);
  }

  Future<void> _onCallDoc(CallRecord? call) async {
    if (call == null || _ended) return;
    final first = _call == null;
    _call = call;
    if (first) {
      _camOn = call.isVideo;
      _speakerOn = call.isVideo;
      if (widget.isCaller) {
        _phase = 'Calling…';
        _ringTimeout = Timer(const Duration(seconds: 45), () async {
          if (!_ended && _call?.status == CallStatus.ringing) {
            await CallService.setStatus(widget.callId, 'missed');
            _finish('No answer');
          }
        });
      }
      const terminal = {
        CallStatus.rejected,
        CallStatus.ended,
        CallStatus.missed,
        CallStatus.busy,
      };
      if (!terminal.contains(call.status)) await _joinRoom(call);
    }
    // Terminal status ends the call on BOTH sides, whoever hung up.
    // (Previously 'ended' only closed the callee, so when the callee
    // hung up the caller's screen kept running.)
    if (call.status == CallStatus.rejected) {
      _finish(widget.isCaller ? 'Call declined' : null);
    } else if (call.status == CallStatus.ended ||
        call.status == CallStatus.missed ||
        call.status == CallStatus.busy) {
      _finish('Call ended');
    } else if (call.status == CallStatus.accepted) {
      _ringTimeout?.cancel();
      if (_timer == null) {
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) setState(() => _elapsed++);
        });
      }
      if (mounted) setState(() => _phase = 'Connected');
    }
    if (mounted) setState(() {});
  }

  Future<void> _joinRoom(CallRecord call) async {
    try {
      final conn = await CallService.fetchConnection(
        roomName: call.roomName,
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
      _room = room;
      _listener = room.createListener();
      _listener!
        ..on<ParticipantConnectedEvent>((_) => _refresh())
        ..on<ParticipantDisconnectedEvent>((_) {
          _refresh();
          // 1-to-1: other side left the room (hung up / closed tab) ->
          // end here too instead of running alone.
          if (!_ended && !(_call?.isGroup ?? false) && _timer != null) {
            CallService.setStatus(widget.callId, 'ended');
            _finish('Call ended');
          }
        })
        ..on<TrackSubscribedEvent>((_) => _refresh())
        ..on<TrackUnsubscribedEvent>((_) => _refresh())
        ..on<TrackMutedEvent>((_) => _refresh())
        ..on<TrackUnmutedEvent>((_) => _refresh())
        ..on<RoomReconnectingEvent>((_) {
          _reconnecting = true;
          _refresh();
        })
        ..on<RoomReconnectedEvent>((_) {
          _reconnecting = false;
          _refresh();
        })
        ..on<RoomDisconnectedEvent>((_) {
          if (!_ended) _finish('Disconnected');
        });
      room.addListener(_refresh);
      await room.connect(conn.serverUrl, conn.token);
      // Web autoplay policy: remote audio stays silent until startAudio()
      // is called from the (user-gesture-initiated) join flow.
      try {
        await room.startAudio();
      } catch (_) {}
      await room.localParticipant?.setMicrophoneEnabled(true);
      if (call.isVideo) {
        await room.localParticipant?.setCameraEnabled(
          true,
          cameraCaptureOptions: _cameraOptions(),
        );
      }
      try {
        await Hardware.instance.setSpeakerphoneOn(_speakerOn);
      } catch (_) {}
      if (mounted) {
        setState(() => _phase = widget.isCaller ? 'Calling…' : 'Connected');
      }
    } catch (e) {
      if (widget.isCaller) {
        await CallService.setStatus(widget.callId, 'ended');
      }
      _finish('Could not join call: $e');
    }
  }

  void _refresh() {
    if (mounted && !_ended) setState(() {});
  }

  Future<void> _toggleMic() async {
    _micOn = !_micOn;
    await _room?.localParticipant?.setMicrophoneEnabled(_micOn);
    _refresh();
  }

  CameraCaptureOptions _cameraOptions() {
    // Capture in the screen's orientation: portrait phone -> portrait
    // video, laptop -> landscape. Default was always 16:9 landscape,
    // which looked heavily zoomed/cropped on a portrait phone.
    final size = View.of(context).physicalSize;
    final portrait = size.height > size.width;
    return CameraCaptureOptions(
      params: portrait
          ? const VideoParameters(dimensions: VideoDimensions(720, 1280))
          : VideoParametersPresets.h720_169,
    );
  }

  Future<void> _toggleCam() async {
    _camOn = !_camOn;
    await _room?.localParticipant?.setCameraEnabled(
      _camOn,
      cameraCaptureOptions: _cameraOptions(),
    );
    _refresh();
  }

  Future<void> _flipCamera() async {
    final pubs = _room?.localParticipant?.videoTrackPublications ?? const [];
    for (final pub in pubs) {
      final track = pub.track;
      if (track is LocalVideoTrack) {
        final devices = await Hardware.instance.videoInputs();
        if (devices.length > 1) {
          final current = track.currentOptions.deviceId;
          final next = devices.firstWhere(
            (d) => d.deviceId != current,
            orElse: () => devices.first,
          );
          await track.switchCamera(next.deviceId);
        }
      }
    }
    _refresh();
  }

  Future<void> _toggleSpeaker() async {
    _speakerOn = !_speakerOn;
    try {
      await Hardware.instance.setSpeakerphoneOn(_speakerOn);
    } catch (_) {
      flowSnack('Speaker', 'Speaker routing is handled by your device.');
    }
    _refresh();
  }

  Future<void> _hangUp() async {
    final status = _call?.status;
    if (widget.isCaller && status == CallStatus.ringing) {
      await CallService.setStatus(widget.callId, 'missed');
    } else {
      await CallService.setStatus(widget.callId, 'ended');
    }
    _finish(null);
  }

  void _finish(String? message) {
    if (_ended) return;
    _ended = true;
    _timer?.cancel();
    _ringTimeout?.cancel();
    _room?.disconnect();
    if (message != null) flowSnack('Call', message);
    if (mounted) Get.back();
  }

  @override
  void dispose() {
    _ended = true;
    _timer?.cancel();
    _ringTimeout?.cancel();
    _callSub?.cancel();
    _listener?.dispose();
    _room?.removeListener(_refresh);
    _room?.disconnect();
    _room?.dispose();
    super.dispose();
  }

  VideoTrack? _videoTrackOf(Participant p) {
    for (final pub in p.videoTrackPublications) {
      final t = pub.track;
      if (t is VideoTrack && !pub.muted) return t;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final call = _call;
    final remotes =
        _room?.remoteParticipants.values.toList() ?? <RemoteParticipant>[];
    final local = _room?.localParticipant;
    final title = call == null
        ? 'ChatFlow call'
        : (call.isGroup && call.groupName.isNotEmpty
              ? call.groupName
              : (widget.isCaller ? call.calleeName : call.callerName));
    final photo = call == null
        ? ''
        : (widget.isCaller ? call.calleePhoto : call.callerPhoto);
    final inCall = _timer != null;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1020),
      body: Stack(
        children: [
          Positioned.fill(
            child: remotes.isEmpty
                ? _waitingView(title, photo, call?.isVideo ?? false)
                : _tileGrid(remotes),
          ),
          if (local != null && (call?.isVideo ?? false))
            Positioned(
              right: 16 - _pipOffset.dx,
              top: MediaQuery.paddingOf(context).top + 76 + _pipOffset.dy,
              width: 104,
              height: 148,
              child: GestureDetector(
                onPanUpdate: (d) => setState(() => _pipOffset += d.delta),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    color: const Color(0xFF232442),
                    child: _videoTrackOf(local) != null && _camOn
                        ? VideoTrackRenderer(
                            _videoTrackOf(local)!,
                            fit: VideoViewFit.contain,
                          )
                        : const Center(
                            child: Icon(
                              Icons.videocam_off_rounded,
                              color: Colors.white54,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Colors.white,
                        ),
                        onPressed: _hangUp,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              inCall
                                  ? FlowUtils.durationText(_elapsed)
                                  : _phase,
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      if (call?.isGroup ?? false)
                        Chip(
                          label: Text('${remotes.length + 1} in call'),
                          backgroundColor: Colors.white24,
                          labelStyle: const TextStyle(color: Colors.white),
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                if (_reconnecting)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: FlowColors.amber,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 9),
                        Text(
                          'Reconnecting…',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(34),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _control(
                          icon: _speakerOn
                              ? Icons.volume_up_rounded
                              : Icons.volume_down_rounded,
                          label: 'Speaker',
                          active: _speakerOn,
                          onTap: _toggleSpeaker,
                        ),
                        if (call?.isVideo ?? false)
                          _control(
                            icon: _camOn
                                ? Icons.videocam_rounded
                                : Icons.videocam_off_rounded,
                            label: 'Camera',
                            active: _camOn,
                            onTap: _toggleCam,
                          ),
                        _control(
                          icon: _micOn
                              ? Icons.mic_rounded
                              : Icons.mic_off_rounded,
                          label: 'Mute',
                          active: !_micOn,
                          onTap: _toggleMic,
                        ),
                        if (call?.isVideo ?? false)
                          _control(
                            icon: Icons.cameraswitch_rounded,
                            label: 'Flip',
                            active: false,
                            onTap: _flipCamera,
                          ),
                        Material(
                          color: FlowColors.danger,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _hangUp,
                            child: const Padding(
                              padding: EdgeInsets.all(16),
                              child: Icon(
                                Icons.call_end_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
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
      ),
    );
  }

  Widget _waitingView(String title, String photo, bool video) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E1B4B), Color(0xFF0F1020)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          if (photo.isNotEmpty)
            Positioned.fill(
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 42, sigmaY: 42),
                child: Image.network(
                  photo,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          Positioned.fill(
            child: Container(color: Colors.black.withValues(alpha: 0.45)),
          ),
          const Positioned.fill(child: FlowWaves(opacity: 0.14)),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FlowAvatar(name: title, photo: photo, radius: 56),
                const SizedBox(height: 18),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(_phase, style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tileGrid(List<RemoteParticipant> remotes) {
    final count = remotes.length;
    if (count == 1) {
      // 1-to-1: remote fills the whole screen; contain-fit shows the
      // full frame (laptop landscape on phone and vice versa) instead
      // of cover-cropping it into a zoomed picture.
      return _tile(remotes.first);
    }
    final cols = count <= 1 ? 1 : (count <= 4 ? 2 : 3);
    return GridView.builder(
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 70,
        bottom: 130,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        childAspectRatio: count == 1 ? 0.62 : 0.85,
      ),
      itemCount: count,
      itemBuilder: (context, i) => _tile(remotes[i]),
    );
  }

  Widget _tile(RemoteParticipant p) {
    final track = _videoTrackOf(p);
    final name = p.name.isEmpty ? 'Participant' : p.name;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF232442),
        border: p.isSpeaking
            ? Border.all(color: const Color(0xFF8B5CF6), width: 3)
            : null,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (track != null)
            VideoTrackRenderer(track, fit: VideoViewFit.contain)
          else
            Center(child: FlowAvatar(name: name, radius: 40)),
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (p.isMuted)
                    const Padding(
                      padding: EdgeInsets.only(right: 5),
                      child: Icon(
                        Icons.mic_off_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  Text(
                    name,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _control({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: active ? Colors.white : Colors.white24,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Icon(
                icon,
                color: active ? FlowColors.tealDark : Colors.white,
                size: 23,
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11.5),
        ),
      ],
    );
  }
}
