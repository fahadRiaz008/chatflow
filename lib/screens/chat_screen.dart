import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/session_controller.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../core/widgets.dart';
import '../models/models.dart';
import '../services/chat_service.dart';
import '../services/cloudinary_service.dart';
import 'call_launcher.dart';
import 'group_screens.dart';
import 'emoji_panel.dart' deferred as emoji_panel;
import 'video_viewer.dart' deferred as video_viewer;
import 'vibe_room.dart' deferred as vibe_room;

/// Open a chat: embedded in the right pane on wide screens, pushed on mobile.
void openChat(BuildContext context, ChatTarget target) {
  final session = Get.find<SessionController>();
  if (MediaQuery.sizeOf(context).width >= 1024) {
    session.selectedChat.value = target;
  } else {
    Get.to(() => ChatScreen(target: target));
  }
}

class _PendingAttachment {
  final Uint8List bytes;
  final String name;
  final String type; // image | video | document
  _PendingAttachment(this.bytes, this.name, this.type);
}

class ChatScreen extends StatefulWidget {
  final ChatTarget target;
  final bool embedded;
  const ChatScreen({super.key, required this.target, this.embedded = false});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final session = Get.find<SessionController>();
  final textCtrl = TextEditingController();
  final scrollCtrl = ScrollController();
  final searchCtrl = TextEditingController();

  Message? _replyTo;
  Message? _editing;
  _PendingAttachment? _pending;
  bool _showEmoji = false;
  bool _sending = false;
  bool _searchMode = false;
  String _searchQuery = '';
  int _searchCursor = 0;
  final Map<String, GlobalKey> _msgKeys = {};

  // voice recording
  final AudioRecorder _recorder = AudioRecorder();
  bool _recording = false;
  int _recordSeconds = 0;
  Timer? _recordTimer;
  Timer? _typingTimer;
  bool _typingSent = false;

  List<String> _participants = const [];
  ChatSummary? _chat;

  String get chatId => widget.target.chatId;
  String get myUid => session.myUid;

  @override
  void initState() {
    super.initState();
    ChatService.markChatRead(chatId);
    textCtrl.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    ChatService.setTyping(chatId, false);
    _typingTimer?.cancel();
    _recordTimer?.cancel();
    _recorder.dispose();
    textCtrl.dispose();
    searchCtrl.dispose();
    scrollCtrl.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (textCtrl.text.trim().isNotEmpty && !_typingSent) {
      _typingSent = true;
      ChatService.setTyping(chatId, true);
    }
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 3), () {
      _typingSent = false;
      ChatService.setTyping(chatId, false);
    });
    setState(() {});
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollCtrl.hasClients) {
        scrollCtrl.animateTo(
          scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ---------- sending ----------
  Future<void> _send() async {
    final text = textCtrl.text.trim();
    if (_editing != null) {
      if (text.isEmpty) return;
      await ChatService.editMessage(chatId, _editing!.id, text);
      setState(() {
        _editing = null;
        textCtrl.clear();
      });
      return;
    }
    if (_pending != null) {
      await _sendAttachment(caption: text);
      return;
    }
    if (text.isEmpty) return;
    textCtrl.clear();
    final reply = _replyPayload();
    setState(() => _replyTo = null);
    try {
      await ChatService.sendMessage(
        target: widget.target,
        participants: _participants.isEmpty
            ? [myUid, widget.target.otherUid ?? '']
            : _participants,
        senderName: session.myName,
        text: text,
        replyTo: reply,
        disappearHours: _chat?.disappearHours ?? 0,
      );
      _scrollToBottom();
    } catch (e) {
      flowSnack('Message failed', '$e', error: true);
    }
  }

  Map<String, dynamic>? _replyPayload() {
    final r = _replyTo;
    if (r == null) return null;
    return {
      'id': r.id,
      'text': r.deletedForEveryone
          ? 'This message was deleted'
          : FlowUtils.previewForType(r.type, r.text),
      'senderName': r.senderId == myUid
          ? 'You'
          : session.userOf(r.senderId).displayName,
      'type': r.type,
    };
  }

  Future<void> _sendAttachment({String caption = ''}) async {
    final pending = _pending;
    if (pending == null || _sending) return;
    setState(() => _sending = true);
    try {
      final url = await CloudinaryService.upload(
        bytes: pending.bytes,
        fileName: pending.name,
        type: pending.type,
      );
      await ChatService.sendMessage(
        target: widget.target,
        participants: _participants,
        senderName: session.myName,
        text: caption,
        type: pending.type,
        fileUrl: url,
        fileName: pending.name,
        replyTo: _replyPayload(),
      );
      setState(() {
        _pending = null;
        _replyTo = null;
        textCtrl.clear();
      });
      _scrollToBottom();
    } catch (e) {
      flowSnack('Upload failed', '$e', error: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _pick(String kind) async {
    try {
      if (kind == 'camera' || kind == 'gallery') {
        final picked = await ImagePicker().pickImage(
          source: kind == 'camera' ? ImageSource.camera : ImageSource.gallery,
          imageQuality: 85,
        );
        if (picked == null) return;
        _pending = _PendingAttachment(
          await picked.readAsBytes(),
          picked.name,
          'image',
        );
      } else if (kind == 'video') {
        final picked = await ImagePicker().pickVideo(
          source: ImageSource.gallery,
        );
        if (picked == null) return;
        _pending = _PendingAttachment(
          await picked.readAsBytes(),
          picked.name,
          'video',
        );
      } else {
        final result = await FilePicker.pickFile(type: FileType.any);
        if (result == null) return;
        final bytes = await result.readAsBytes();
        _pending = _PendingAttachment(bytes, result.name, 'document');
      }
      setState(() => _showEmoji = false);
    } catch (e) {
      flowSnack('Could not pick file', '$e', error: true);
    }
  }

  void _attachmentSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
          child: Wrap(
            alignment: WrapAlignment.spaceAround,
            spacing: 18,
            runSpacing: 14,
            children: [
              _attachBtn(
                ctx,
                Icons.photo_camera_rounded,
                'Camera',
                FlowColors.coral,
                () => _pick('camera'),
              ),
              _attachBtn(
                ctx,
                Icons.photo_library_rounded,
                'Gallery',
                FlowColors.violet,
                () => _pick('gallery'),
              ),
              _attachBtn(
                ctx,
                Icons.videocam_rounded,
                'Video',
                FlowColors.danger,
                () => _pick('video'),
              ),
              _attachBtn(
                ctx,
                Icons.insert_drive_file_rounded,
                'Document',
                const Color(0xFF2D9CDB),
                () => _pick('document'),
              ),
              _attachBtn(
                ctx,
                Icons.poll_rounded,
                'Poll',
                FlowColors.emerald,
                _createPoll,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _attachBtn(
    BuildContext ctx,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: color,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              Navigator.pop(ctx);
              onTap();
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  // ---------- voice ----------
  Future<void> _startRecording() async {
    if (!await _recorder.hasPermission()) {
      flowSnack(
        'Microphone needed',
        'Allow microphone permission to send voice notes.',
        error: true,
      );
      return;
    }
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
      ),
      path: 'chatflow_voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
    );
    setState(() {
      _recording = true;
      _recordSeconds = 0;
    });
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _recordSeconds++);
    });
  }

  Future<void> _stopRecording({required bool send}) async {
    _recordTimer?.cancel();
    final seconds = _recordSeconds;
    final path = await _recorder.stop();
    setState(() => _recording = false);
    if (!send || path == null) return;
    setState(() => _sending = true);
    try {
      final bytes = await XFile(path).readAsBytes();
      final url = await CloudinaryService.upload(
        bytes: bytes,
        fileName: 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
        type: 'voice',
      );
      await ChatService.sendMessage(
        target: widget.target,
        participants: _participants,
        senderName: session.myName,
        type: 'voice',
        fileUrl: url,
        fileName: 'Voice message',
        durationSec: seconds,
        replyTo: _replyPayload(),
      );
      setState(() => _replyTo = null);
      _scrollToBottom();
    } catch (e) {
      flowSnack('Voice note failed', '$e', error: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  // ---------- message actions ----------
  void _messageActions(Message msg) {
    final mine = msg.senderId == myUid;
    final starred = msg.starredBy(myUid);
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final emoji in ['❤️', '😂', '😮', '😢', '🙏', '👍'])
                    InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        Navigator.pop(ctx);
                        final current = msg.reactions[myUid] as String?;
                        ChatService.react(
                          chatId,
                          msg.id,
                          current == emoji ? null : emoji,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 27),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _actionTile(ctx, Icons.reply_rounded, 'Reply', () {
                      setState(() {
                        _replyTo = msg;
                        _editing = null;
                      });
                    }),
                    if (msg.text.isNotEmpty && !msg.deletedForEveryone)
                      _actionTile(ctx, Icons.copy_rounded, 'Copy', () {
                        Clipboard.setData(ClipboardData(text: msg.text));
                        flowSnack('Copied', 'Message copied to clipboard.');
                      }),
                    _actionTile(
                      ctx,
                      Icons.forward_rounded,
                      'Forward',
                      () => _forward(msg),
                    ),
                    _actionTile(
                      ctx,
                      starred ? Icons.star_rounded : Icons.star_border_rounded,
                      starred ? 'Unstar' : 'Star',
                      () => ChatService.toggleStar(chatId, msg.id, !starred),
                    ),
                    if (mine && msg.type == 'text' && !msg.deletedForEveryone)
                      _actionTile(ctx, Icons.edit_outlined, 'Edit', () {
                        setState(() {
                          _editing = msg;
                          _replyTo = null;
                          textCtrl.text = msg.text;
                        });
                      }),
                    _actionTile(
                      ctx,
                      Icons.info_outline_rounded,
                      'Message info',
                      () => _messageInfo(msg),
                    ),
                    _actionTile(
                      ctx,
                      Icons.delete_outline_rounded,
                      'Delete for me',
                      () => ChatService.deleteForMe(chatId, msg.id),
                    ),
                    if (mine && !msg.deletedForEveryone)
                      _actionTile(
                        ctx,
                        Icons.delete_forever_outlined,
                        'Delete for everyone',
                        () => ChatService.deleteForEveryone(chatId, msg.id),
                        danger: true,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionTile(
    BuildContext ctx,
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool danger = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: danger ? FlowColors.danger : null),
      title: Text(
        label,
        style: TextStyle(color: danger ? FlowColors.danger : null),
      ),
      onTap: () {
        Navigator.pop(ctx);
        onTap();
      },
    );
  }

  void _messageInfo(Message msg) {
    final readNames = msg.readBy
        .where((u) => u != myUid)
        .map((u) => session.userOf(u as String).displayName)
        .join(', ');
    final deliveredNames = msg.deliveredTo
        .where((u) => u != myUid)
        .map((u) => session.userOf(u as String).displayName)
        .join(', ');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Message info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.done_all_rounded, color: FlowColors.tickBlue),
              title: const Text('Read by'),
              subtitle: Text(readNames.isEmpty ? '—' : readNames),
            ),
            ListTile(
              leading: const Icon(Icons.done_all_rounded),
              title: const Text('Delivered to'),
              subtitle: Text(deliveredNames.isEmpty ? '—' : deliveredNames),
            ),
            if (msg.time != null)
              ListTile(
                leading: const Icon(Icons.schedule_rounded),
                title: const Text('Sent'),
                subtitle: Text(
                  '${FlowUtils.dateSeparator(msg.time!)} · ${FlowUtils.timeOfDay(msg.time!)}',
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _forward(Message msg) async {
    final chats = await ChatService.chatsStream().first;
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                'Forward to…',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final chat in chats.where((c) => !c.deletedFor(myUid)))
                    Builder(
                      builder: (context) {
                        final title = chat.isGroup
                            ? chat.groupName
                            : session.userOf(chat.otherUid(myUid)).displayName;
                        final photo = chat.isGroup
                            ? chat.groupPhoto
                            : session.userOf(chat.otherUid(myUid)).photo;
                        return ListTile(
                          leading: FlowAvatar(name: title, photo: photo),
                          title: Text(title),
                          subtitle: Text(chat.isGroup ? 'Group' : 'Chat'),
                          onTap: () async {
                            Navigator.pop(ctx);
                            await ChatService.sendMessage(
                              target: ChatTarget(
                                chatId: chat.chatId,
                                otherUid: chat.isGroup
                                    ? null
                                    : chat.otherUid(myUid),
                                isGroup: chat.isGroup,
                              ),
                              participants: chat.participants,
                              senderName: session.myName,
                              text: msg.text,
                              type: msg.type,
                              fileUrl: msg.fileUrl,
                              fileName: msg.fileName,
                              durationSec: msg.durationSec,
                              forwarded: true,
                            );
                            flowSnack('Forwarded', 'Message sent to $title.');
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- header actions ----------
  void _call(bool video) {
    final chat = _chat;
    if (chat == null) return;
    if (widget.target.isGroup) {
      startCallAndOpen(
        participantUids: _participants.where((p) => p != myUid).toList(),
        calleeName: chat.groupName,
        calleePhoto: chat.groupPhoto,
        video: video,
        isGroup: true,
        groupName: chat.groupName,
      );
    } else {
      final other = session.userOf(widget.target.otherUid ?? '');
      startCallAndOpen(
        participantUids: [other.uid],
        calleeName: other.displayName,
        calleePhoto: other.photo,
        video: video,
      );
    }
  }

  void _openInfo() {
    if (widget.target.isGroup) {
      Get.to(() => GroupInfoScreen(chatId: chatId));
    } else {
      Get.to(
        () => ContactInfoScreen(
          uid: widget.target.otherUid ?? '',
          chatId: chatId,
        ),
      );
    }
  }

  void _wallpaperSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Chat wallpaper',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Pick a cute texture for this chat.',
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          Navigator.pop(ctx);
                          final picked = await ImagePicker().pickImage(
                            source: ImageSource.gallery,
                            maxWidth: 1200,
                            imageQuality: 80,
                          );
                          if (picked == null) return;
                          final bytes = await picked.readAsBytes();
                          session.setCustomWallpaper(
                            chatId,
                            base64Encode(bytes),
                          );
                          if (mounted) setState(() {});
                          flowSnack(
                            'Wallpaper set',
                            'Your gallery photo is now this chat\'s wallpaper.',
                          );
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 64,
                              height: 88,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: LinearGradient(
                                  colors: [
                                    FlowThemes.current.primary,
                                    FlowThemes.current.gradientEnd,
                                  ],
                                ),
                              ),
                              child: const Icon(
                                Icons.photo_library_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'My gallery',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      for (var i = 0; i < Wallpapers.names.length; i++)
                        InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            session.setWallpaper(chatId, i);
                            Navigator.pop(ctx);
                            setState(() {});
                          },
                          child: Column(
                            children: [
                              WallpaperThumb(
                                index: i,
                                selected: session.wallpaperFor(chatId) == i,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                Wallpapers.names[i],
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirm(String title, String body, VoidCallback action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (ok == true) action();
  }

  // ---------- build ----------
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: ChatService.chatDoc(chatId).snapshots(),
      builder: (context, chatSnap) {
        final data = chatSnap.data?.data() ?? const <String, dynamic>{};
        _chat = ChatSummary(chatId, data);
        _participants = _chat!.participants.isEmpty
            ? [myUid, widget.target.otherUid ?? '']
            : _chat!.participants;
        final other = widget.target.isGroup
            ? null
            : session.userOf(widget.target.otherUid ?? '');
        final title = widget.target.isGroup
            ? _chat!.groupName
            : other!.displayName;
        final photo = widget.target.isGroup ? _chat!.groupPhoto : other!.photo;
        final typing = _chat!.typingUids(myUid);
        final subtitle = typing.isNotEmpty
            ? (widget.target.isGroup
                  ? '${session.userOf(typing.first).displayName} is typing…'
                  : 'typing…')
            : widget.target.isGroup
            ? '${_participants.length} members'
            : FlowUtils.lastSeenText(
                online: other!.online,
                lastSeen: other.lastSeen,
                privacyAllows: other.privacyFlag('lastSeen'),
              );
        final blockedOther =
            !widget.target.isGroup &&
            session.blocked.contains(widget.target.otherUid);

        return Scaffold(
          appBar: AppBar(
            leading: widget.embedded
                ? null
                : IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => Get.back(),
                  ),
            titleSpacing: widget.embedded ? 16 : 0,
            title: _searchMode
                ? TextField(
                    controller: searchCtrl,
                    autofocus: true,
                    onChanged: (v) => setState(() {
                      _searchQuery = v.toLowerCase();
                      _searchCursor = 0;
                    }),
                    decoration: const InputDecoration(
                      hintText: 'Search in conversation',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  )
                : InkWell(
                    onTap: _openInfo,
                    child: Row(
                      children: [
                        FlowAvatar(
                          name: title,
                          photo: photo,
                          radius: 20,
                          online: other?.online ?? false,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (subtitle.isNotEmpty)
                                Text(
                                  subtitle,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: typing.isNotEmpty
                                        ? FlowColors.emerald
                                        : Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.6),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
            actions: _searchMode
                ? [
                    IconButton(
                      tooltip: 'Previous match',
                      icon: const Icon(Icons.keyboard_arrow_up_rounded),
                      onPressed: () => _jumpSearch(-1),
                    ),
                    IconButton(
                      tooltip: 'Next match',
                      icon: const Icon(Icons.keyboard_arrow_down_rounded),
                      onPressed: () => _jumpSearch(1),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() {
                        _searchMode = false;
                        _searchQuery = '';
                        searchCtrl.clear();
                      }),
                    ),
                  ]
                : [
                    IconButton(
                      tooltip: 'Video call',
                      icon: const Icon(Icons.videocam_outlined),
                      onPressed: () => _call(true),
                    ),
                    IconButton(
                      tooltip: 'Audio call',
                      icon: const Icon(Icons.call_outlined),
                      onPressed: () => _call(false),
                    ),
                    IconButton(
                      tooltip: 'More',
                      icon: const Icon(Icons.more_vert),
                      onPressed: () => _chatMoreMenu(blockedOther),
                    ),
                  ],
          ),
          body: ChatWallpaper(
            index: session.wallpaperFor(chatId),
            customImage: session.customWallpaperFor(chatId),
            child: Column(
              children: [
                if (widget.target.isGroup)
                  DeferredWidget(
                    load: vibe_room.loadLibrary,
                    builder: () => vibe_room.VibeRoomStrip(
                      chatId: chatId,
                      groupName: title,
                    ),
                  ),
                Expanded(child: _messageList(other)),
                if (blockedOther)
                  _blockedBar(other!)
                else ...[
                  if (_replyTo != null || _editing != null) _replyBar(),
                  if (_pending != null) _pendingBar(),
                  _composer(),
                  if (_showEmoji)
                    SizedBox(
                      height: 300,
                      child: DeferredWidget(
                        load: emoji_panel.loadLibrary,
                        builder: () => emoji_panel.EmojiPanel(
                          onEmoji: (emoji) {
                            textCtrl.text += emoji;
                            _onTextChanged();
                          },
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------- polls + disappearing ----------
  Future<void> _createPoll() async {
    final questionCtrl = TextEditingController();
    final optionCtrls = [TextEditingController(), TextEditingController()];
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Create poll'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: questionCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Question',
                    hintText: 'Ask something…',
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < optionCtrls.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      controller: optionCtrls[i],
                      decoration: InputDecoration(labelText: 'Option ${i + 1}'),
                    ),
                  ),
                if (optionCtrls.length < 6)
                  TextButton.icon(
                    onPressed: () => setLocal(
                      () => optionCtrls.add(TextEditingController()),
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add option'),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Send poll'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final question = questionCtrl.text.trim();
    final options = optionCtrls
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (question.isEmpty || options.length < 2) {
      flowSnack(
        'Poll incomplete',
        'Add a question and at least 2 options.',
        error: true,
      );
      return;
    }
    await ChatService.sendMessage(
      target: widget.target,
      participants: _participants.isEmpty
          ? [myUid, widget.target.otherUid ?? '']
          : _participants,
      senderName: session.myName,
      text: question,
      type: 'poll',
      extra: {'pollOptions': options, 'pollVotes': <String, dynamic>{}},
      disappearHours: _chat?.disappearHours ?? 0,
    );
    _scrollToBottom();
  }

  Widget _pollContent(Message msg) {
    final palette = FlowThemes.current;
    final votes = msg.pollVotes;
    final total = votes.length;
    final myVote = (votes[myUid] as num?)?.toInt();
    return SizedBox(
      width: 250,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.poll_rounded, size: 17, color: palette.primary),
              const SizedBox(width: 6),
              const Text(
                'POLL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            msg.text,
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < msg.pollOptions.length; i++)
            Builder(
              builder: (_) {
                final count = votes.values
                    .where((v) => (v as num?)?.toInt() == i)
                    .length;
                final pct = total == 0 ? 0.0 : count / total;
                final selected = myVote == i;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => ChatServiceExtras.votePoll(chatId, msg.id, i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? palette.primary
                              : palette.primary.withValues(alpha: 0.3),
                          width: selected ? 1.6 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                selected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: 17,
                                color: palette.primary,
                              ),
                              const SizedBox(width: 7),
                              Expanded(child: Text(msg.pollOptions[i])),
                              Text(
                                total == 0 ? '' : '${(pct * 100).round()}%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          if (total > 0) ...[
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: pct,
                                minHeight: 5,
                                backgroundColor: palette.primary.withValues(
                                  alpha: 0.15,
                                ),
                                valueColor: AlwaysStoppedAnimation(
                                  palette.primary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          Text(
            total == 0
                ? 'Tap an option to vote'
                : '$total vote${total == 1 ? '' : 's'}',
            style: const TextStyle(fontSize: 11.5, color: FlowColors.muted),
          ),
        ],
      ),
    );
  }

  void _disappearingSheet() {
    final current = _chat?.disappearHours ?? 0;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Row(
                children: [
                  Icon(Icons.timer_outlined),
                  SizedBox(width: 10),
                  Text(
                    'Disappearing messages',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'New messages in this chat will disappear after the time you choose.',
                  style: TextStyle(color: FlowColors.muted, fontSize: 13),
                ),
              ),
            ),
            for (final (hours, label) in [
              (0, 'Off'),
              (24, '24 hours'),
              (24 * 7, '7 days'),
              (24 * 90, '90 days'),
            ])
              ListTile(
                leading: Icon(
                  current == hours
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: FlowThemes.current.primary,
                ),
                title: Text(label),
                onTap: () async {
                  Navigator.pop(ctx);
                  await ChatServiceExtras.setDisappearing(chatId, hours);
                  flowSnack(
                    'Disappearing messages',
                    hours == 0
                        ? 'Turned off for this chat.'
                        : 'New messages will disappear after $label.',
                  );
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  /// Clean professional floating menu card (same style app-wide).
  Future<void> _chatMoreMenu(bool blockedOther) async {
    final palette = FlowThemes.current;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final items = <(String, IconData, String)>[
      (
        'info',
        Icons.info_outline_rounded,
        widget.target.isGroup ? 'Group info' : 'View contact',
      ),
      ('search', Icons.search_rounded, 'Search'),
      ('wallpaper', Icons.wallpaper_rounded, 'Wallpaper'),
      ('disappearing', Icons.timer_outlined, 'Disappearing messages'),
      ('clear', Icons.cleaning_services_outlined, 'Clear chat'),
      if (!widget.target.isGroup)
        ('block', Icons.block_rounded, blockedOther ? 'Unblock' : 'Block'),
    ];
    final choice = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Menu',
      barrierColor: Colors.black.withValues(alpha: 0.25),
      transitionDuration: const Duration(milliseconds: 200),
      transitionBuilder: (_, anim, _, child) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0.05, -0.03),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
      ),
      pageBuilder: (ctx, _, _) => Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 64, 12, 16),
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 262,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (dark ? palette.darkSurface : Colors.white).withValues(
                  alpha: 0.97,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.black.withValues(alpha: dark ? 0.2 : 0.06),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (value, icon, label) in items)
                    ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      leading: Icon(icon, size: 21, color: palette.primaryDeep),
                      title: Text(
                        label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.5,
                        ),
                      ),
                      onTap: () => Navigator.pop(ctx, value),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (choice != null && mounted) _menuAction(choice);
  }

  void _menuAction(String value) {
    switch (value) {
      case 'info':
        _openInfo();
        break;
      case 'search':
        setState(() => _searchMode = true);
        break;
      case 'wallpaper':
        _wallpaperSheet();
        break;
      case 'disappearing':
        _disappearingSheet();
        break;
      case 'clear':
        _confirm(
          'Clear chat?',
          'All messages in this chat will be cleared for you.',
          () async {
            await ChatService.clearChat(chatId);
            flowSnack('Chat cleared', 'Messages cleared for you.');
          },
        );
        break;
      case 'block':
        final other = session.userOf(widget.target.otherUid ?? '');
        if (session.blocked.contains(other.uid)) {
          ChatService.unblock(other.uid);
          flowSnack('Unblocked', '${other.displayName} can message you again.');
        } else {
          _confirm(
            'Block ${other.displayName}?',
            'They will no longer be able to message or call you.',
            () {
              ChatService.block(other.uid);
              flowSnack('Blocked', '${other.displayName} has been blocked.');
            },
          );
        }
        break;
    }
  }

  List<Message> _visibleMessages = const [];

  void _jumpSearch(int delta) {
    if (_searchQuery.isEmpty) return;
    final matches = _visibleMessages
        .where((m) => m.text.toLowerCase().contains(_searchQuery))
        .toList();
    if (matches.isEmpty) {
      flowSnack('Search', 'No matches found.');
      return;
    }
    _searchCursor = (_searchCursor + delta) % matches.length;
    if (_searchCursor < 0) _searchCursor += matches.length;
    final key = _msgKeys[matches[_searchCursor].id];
    final ctx = key?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        alignment: 0.4,
      );
    }
    flowSnack('Search', '${_searchCursor + 1} of ${matches.length} matches');
  }

  Widget _messageList(AppUser? other) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: ChatService.messages(chatId).orderBy('time').snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final deletedAt = tsToDate(_chat?.data['deletedFor']?[myUid]);
        final messages = (snap.data?.docs ?? const [])
            .map((d) => Message(d.id, d.data()))
            .where((m) => !m.deletedFor(myUid) && !m.expired)
            .where(
              (m) =>
                  deletedAt == null ||
                  m.time == null ||
                  m.time!.isAfter(deletedAt),
            )
            .toList();
        _visibleMessages = messages;
        // Keep unread at zero while this chat is open.
        if ((_chat?.unreadFor(myUid) ?? 0) > 0) {
          ChatService.markChatRead(chatId);
        }
        if (messages.isEmpty) {
          return const EmptyState(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'No messages yet',
            subtitle: 'Say hello and start the conversation.',
          );
        }
        _scrollToBottom();
        final typingNow = (_chat?.typingUids(myUid) ?? const []).isNotEmpty;
        return ListView.builder(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          itemCount: messages.length + (typingNow ? 1 : 0),
          itemBuilder: (context, i) {
            if (typingNow && i == messages.length) {
              return const Align(
                alignment: Alignment.centerLeft,
                child: _TypingDots(),
              );
            }
            final msg = messages[i];
            final prev = i > 0 ? messages[i - 1] : null;
            final showDate =
                msg.time != null &&
                (prev?.time == null ||
                    !FlowUtils.sameDay(prev!.time!, msg.time!));
            final next = i + 1 < messages.length ? messages[i + 1] : null;
            final lastInGroup =
                next == null ||
                next.senderId != msg.senderId ||
                (next.time != null &&
                    msg.time != null &&
                    next.time!.difference(msg.time!).inMinutes > 5);
            final firstInGroup =
                prev == null ||
                prev.senderId != msg.senderId ||
                showDate ||
                (prev.time != null &&
                    msg.time != null &&
                    msg.time!.difference(prev.time!).inMinutes > 5);
            return Column(
              children: [
                if (showDate)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Text(
                        FlowUtils.dateSeparator(msg.time!),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                _bubble(
                  msg,
                  other,
                  lastInGroup: lastInGroup,
                  firstInGroup: firstInGroup,
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _bubble(
    Message msg,
    AppUser? other, {
    bool lastInGroup = true,
    bool firstInGroup = true,
  }) {
    final mine = msg.senderId == myUid;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final palette = FlowThemes.current;
    final bubbleColor = dark ? palette.darkSurface : Colors.white;
    final mineColor = dark ? palette.darkSurfaceHigh : palette.softBubble;
    final highlighted =
        _searchQuery.isNotEmpty &&
        msg.text.toLowerCase().contains(_searchQuery);
    final key = _msgKeys.putIfAbsent(msg.id, () => GlobalKey());

    Widget content;
    if (msg.deletedForEveryone) {
      content = const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.block_rounded, size: 16, color: FlowColors.muted),
          SizedBox(width: 6),
          Text(
            'This message was deleted',
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: FlowColors.muted,
            ),
          ),
        ],
      );
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.target.isGroup && !mine && firstInGroup)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                msg.senderName.isEmpty
                    ? session.userOf(msg.senderId).displayName
                    : msg.senderName,
                style: TextStyle(
                  color: FlowColors.avatarColor(msg.senderId),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          if (msg.forwarded)
            const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.forward_rounded,
                    size: 14,
                    color: FlowColors.muted,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Forwarded',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontStyle: FontStyle.italic,
                      color: FlowColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          if (msg.replyTo != null) _quoteBox(msg.replyTo!),
          _mediaContent(msg),
          if (msg.type == 'poll') _pollContent(msg),
          if (msg.text.isNotEmpty && msg.type != 'poll')
            Padding(
              padding: EdgeInsets.only(top: msg.type == 'text' ? 0 : 6),
              child: _highlightedText(msg.text),
            ),
        ],
      );
    }

    final reactions = msg.reactions.values.whereType<String>().toList();
    final tick = mine
        ? tickState(
            isRead: msg.isRead,
            readBy: msg.readBy,
            deliveredTo: msg.deliveredTo,
            otherUid: widget.target.otherUid ?? '',
            readReceiptsAllowed: other?.privacyFlag('readReceipts') ?? true,
            isGroup: widget.target.isGroup,
            participants: _participants,
            myUid: myUid,
          )
        : null;

    return Align(
      key: key,
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (widget.target.isGroup && !mine) ...[
            SizedBox(
              width: 32,
              child: lastInGroup
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FlowAvatar(
                        name: session.userOf(msg.senderId).displayName,
                        photo: session.userOf(msg.senderId).photo,
                        radius: 14,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Dismissible(
              key: ValueKey('swipe_${msg.id}'),
              direction: DismissDirection.startToEnd,
              confirmDismiss: (_) async {
                HapticFeedback.mediumImpact();
                setState(() {
                  _replyTo = msg;
                  _editing = null;
                });
                return false;
              },
              background: Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Icon(Icons.reply_rounded, color: FlowColors.emerald),
                ),
              ),
              child: GestureDetector(
                onLongPress: () => _messageActions(msg),
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.78 > 520
                        ? 520
                        : MediaQuery.sizeOf(context).width * 0.78,
                  ),
                  margin: EdgeInsets.only(
                    top: 2,
                    bottom: reactions.isEmpty ? (lastInGroup ? 5 : 1.5) : 12,
                    left: mine ? 40 : 0,
                    right: mine ? 0 : 40,
                  ),
                  padding: const EdgeInsets.fromLTRB(13, 9, 13, 7),
                  decoration: BoxDecoration(
                    color: mine ? null : bubbleColor,
                    gradient: mine
                        ? LinearGradient(
                            colors: [
                              FlowThemes.current.primary,
                              FlowThemes.current.gradientEnd,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(!mine && !firstInGroup ? 8 : 22),
                      topRight: Radius.circular(mine && !firstInGroup ? 8 : 22),
                      bottomLeft: Radius.circular(
                        mine || !lastInGroup ? 22 : 6,
                      ),
                      bottomRight: Radius.circular(
                        !mine || !lastInGroup ? 22 : 6,
                      ),
                    ),
                    border: highlighted
                        ? Border.all(color: FlowColors.amber, width: 2)
                        : mine
                        ? null
                        : Border.all(
                            color: Theme.of(
                              context,
                            ).colorScheme.outlineVariant.withValues(alpha: 0.7),
                          ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 5,
                        offset: const Offset(0, 1.5),
                      ),
                    ],
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DefaultTextStyle.merge(
                            style: TextStyle(
                              color: mine
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                            child: content,
                          ),
                          const SizedBox(height: 2),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (msg.starredBy(myUid))
                                  const Padding(
                                    padding: EdgeInsets.only(right: 4),
                                    child: Icon(
                                      Icons.star_rounded,
                                      size: 13,
                                      color: FlowColors.muted,
                                    ),
                                  ),
                                if (msg.edited && !msg.deletedForEveryone)
                                  const Padding(
                                    padding: EdgeInsets.only(right: 4),
                                    child: Text(
                                      'edited',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: FlowColors.muted,
                                      ),
                                    ),
                                  ),
                                Text(
                                  msg.time == null
                                      ? ''
                                      : FlowUtils.timeOfDay(msg.time!),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: mine
                                        ? Colors.white.withValues(alpha: 0.85)
                                        : FlowColors.muted,
                                  ),
                                ),
                                if (tick != null) ...[
                                  const SizedBox(width: 4),
                                  Ticks(state: tick, size: 15),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (reactions.isNotEmpty)
                        Positioned(
                          bottom: -18,
                          right: mine ? 0 : null,
                          left: mine ? null : 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 5,
                                ),
                              ],
                            ),
                            child: Text(
                              reactions.toSet().join(' ') +
                                  (reactions.length > 1
                                      ? ' ${reactions.length}'
                                      : ''),
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _highlightedText(String text) {
    if (_searchQuery.isEmpty || !text.toLowerCase().contains(_searchQuery)) {
      return Text(text, style: const TextStyle(fontSize: 15.5, height: 1.35));
    }
    final lower = text.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    while (true) {
      final idx = lower.indexOf(_searchQuery, start);
      if (idx < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (idx > start) spans.add(TextSpan(text: text.substring(start, idx)));
      spans.add(
        TextSpan(
          text: text.substring(idx, idx + _searchQuery.length),
          style: const TextStyle(
            backgroundColor: Color(0xFFFFE082),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      start = idx + _searchQuery.length;
    }
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 15.2,
          height: 1.32,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        children: spans,
      ),
    );
  }

  Widget _quoteBox(Map<String, dynamic> reply) {
    return Container(
      margin: EdgeInsets.only(bottom: 6),
      padding: EdgeInsets.fromLTRB(9, 6, 9, 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(9),
        border: Border(left: BorderSide(color: FlowColors.emerald, width: 3.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            (reply['senderName'] ?? '') as String,
            style: TextStyle(
              color: FlowColors.emeraldDeep,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
          Text(
            (reply['text'] ?? '') as String,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: FlowColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _mediaContent(Message msg) {
    switch (msg.type) {
      case 'image':
        return InkWell(
          onTap: () => Get.to(() => _ImageViewer(url: msg.fileUrl)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              msg.fileUrl,
              width: 280,
              height: 210,
              fit: BoxFit.cover,
              loadingBuilder: (_, child, progress) => progress == null
                  ? child
                  : const SizedBox(
                      width: 280,
                      height: 210,
                      child: Center(child: CircularProgressIndicator()),
                    ),
              errorBuilder: (_, _, _) => const SizedBox(
                width: 260,
                height: 120,
                child: Center(child: Icon(Icons.broken_image_outlined)),
              ),
            ),
          ),
        );
      case 'video':
        return InkWell(
          onTap: () async {
            await video_viewer.loadLibrary();
            Get.to(() => video_viewer.VideoViewer(url: msg.fileUrl));
          },
          child: Container(
            width: 280,
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  FlowThemes.current.nav,
                  FlowThemes.current.primaryDeep,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: CircleAvatar(
                radius: 27,
                backgroundColor: Colors.white24,
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          ),
        );
      case 'voice':
        return _VoiceBubble(
          url: msg.fileUrl,
          durationSec: msg.durationSec,
          mine: msg.senderId == myUid,
          senderName: session.userOf(msg.senderId).displayName,
          senderPhoto: session.userOf(msg.senderId).photo,
        );
      case 'document':
        return InkWell(
          onTap: () async {
            final uri = Uri.tryParse(msg.fileUrl);
            if (uri != null) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.insert_drive_file_rounded,
                  color: Color(0xFF2D9CDB),
                  size: 34,
                ),
                const SizedBox(width: 9),
                Flexible(
                  child: Text(
                    msg.fileName.isEmpty ? 'Document' : msg.fileName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.download_rounded, size: 19),
              ],
            ),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _replyBar() {
    final editing = _editing != null;
    final label = editing
        ? 'Editing message'
        : 'Replying to ${_replyTo!.senderId == myUid ? 'yourself' : session.userOf(_replyTo!.senderId).displayName}';
    final preview = editing
        ? _editing!.text
        : FlowUtils.previewForType(_replyTo!.type, _replyTo!.text);
    return Container(
      margin: EdgeInsets.fromLTRB(10, 6, 10, 0),
      padding: EdgeInsets.fromLTRB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: FlowColors.emerald, width: 4)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: FlowColors.emeraldDeep,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                Text(
                  preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: FlowColors.muted),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => setState(() {
              _replyTo = null;
              if (_editing != null) {
                _editing = null;
                textCtrl.clear();
              }
            }),
          ),
        ],
      ),
    );
  }

  Widget _pendingBar() {
    final p = _pending!;
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 6, 10, 0),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          if (p.type == 'image')
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.memory(
                p.bytes,
                width: 52,
                height: 52,
                fit: BoxFit.cover,
              ),
            )
          else
            Icon(
              p.type == 'video'
                  ? Icons.videocam_rounded
                  : Icons.insert_drive_file_rounded,
              size: 38,
              color: FlowColors.emeraldDeep,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => setState(() => _pending = null),
          ),
        ],
      ),
    );
  }

  Widget _blockedBar(AppUser other) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.block_rounded, color: FlowColors.danger),
            const SizedBox(width: 10),
            Expanded(child: Text('You blocked ${other.displayName}.')),
            TextButton(
              onPressed: () => ChatService.unblock(other.uid),
              child: const Text('Unblock'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _composer() {
    final hasText = textCtrl.text.trim().isNotEmpty || _pending != null;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(27),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: _recording
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        child: Row(
                          children: [
                            const _BlinkingDot(),
                            const SizedBox(width: 9),
                            Text(
                              FlowUtils.durationText(_recordSeconds),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Recording voice note…',
                                style: TextStyle(color: FlowColors.muted),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Cancel recording',
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: FlowColors.danger,
                              ),
                              onPressed: () => _stopRecording(send: false),
                            ),
                          ],
                        ),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          IconButton(
                            tooltip: 'Emoji',
                            icon: Icon(
                              _showEmoji
                                  ? Icons.keyboard_rounded
                                  : Icons.emoji_emotions_outlined,
                              color: FlowColors.muted,
                            ),
                            onPressed: () =>
                                setState(() => _showEmoji = !_showEmoji),
                          ),
                          Expanded(
                            child: Focus(
                              onKeyEvent: (node, event) {
                                if (event is KeyDownEvent &&
                                    (event.logicalKey ==
                                            LogicalKeyboardKey.enter ||
                                        event.logicalKey ==
                                            LogicalKeyboardKey.numpadEnter) &&
                                    !HardwareKeyboard.instance.isShiftPressed) {
                                  if (!_sending &&
                                      (textCtrl.text.trim().isNotEmpty ||
                                          _pending != null)) {
                                    _send();
                                  }
                                  return KeyEventResult.handled;
                                }
                                return KeyEventResult.ignored;
                              },
                              child: TextField(
                                controller: textCtrl,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) {
                                  if (!_sending &&
                                      (textCtrl.text.trim().isNotEmpty ||
                                          _pending != null))
                                    _send();
                                },
                                minLines: 1,
                                maxLines: 5,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: InputDecoration(
                                  hintText: _pending != null
                                      ? 'Add a caption…'
                                      : 'Message',
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Attach',
                            icon: const Icon(
                              Icons.attach_file_rounded,
                              color: FlowColors.muted,
                            ),
                            onPressed: _attachmentSheet,
                          ),
                          if (!hasText)
                            IconButton(
                              tooltip: 'Camera',
                              icon: const Icon(
                                Icons.photo_camera_outlined,
                                color: FlowColors.muted,
                              ),
                              onPressed: () => _pick('camera'),
                            ),
                        ],
                      ),
              ),
            ),
            SizedBox(width: 7),
            Material(
              color: FlowColors.emerald,
              shape: const CircleBorder(),
              elevation: 3,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _sending
                    ? null
                    : _recording
                    ? () => _stopRecording(send: true)
                    : hasText
                    ? _send
                    : _startRecording,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: _sending
                      ? const SizedBox(
                          width: 23,
                          height: 23,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          _recording || hasText
                              ? Icons.send_rounded
                              : Icons.mic_rounded,
                          color: Colors.white,
                          size: 23,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();
  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
          bottomRight: Radius.circular(16),
          bottomLeft: Radius.circular(4),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 5),
        ],
      ),
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: EdgeInsets.only(right: i == 2 ? 0 : 4),
                child: Transform.translate(
                  offset: Offset(
                    0,
                    -4 *
                        (0.5 +
                            0.5 *
                                ((i - _c.value * 3).abs() < 1
                                    ? 1 - (i - _c.value * 3).abs()
                                    : 0)),
                  ),
                  child: const CircleAvatar(
                    radius: 4,
                    backgroundColor: FlowColors.muted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BlinkingDot extends StatefulWidget {
  const _BlinkingDot();
  @override
  State<_BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<_BlinkingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _c,
    child: const CircleAvatar(radius: 6, backgroundColor: FlowColors.danger),
  );
}

class _VoiceBubble extends StatefulWidget {
  final String url;
  final int durationSec;
  final bool mine;
  final String senderName;
  final String senderPhoto;
  const _VoiceBubble({
    required this.url,
    required this.durationSec,
    required this.mine,
    required this.senderName,
    required this.senderPhoto,
  });
  @override
  State<_VoiceBubble> createState() => _VoiceBubbleState();
}

class _VoiceBubbleState extends State<_VoiceBubble> {
  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;
  double _speed = 1.0;
  Duration _pos = Duration.zero;
  Duration _dur = Duration.zero;
  final List<StreamSubscription> _subs = [];

  @override
  void initState() {
    super.initState();
    _dur = Duration(seconds: widget.durationSec);
    _subs.add(
      _player.onPositionChanged.listen((d) {
        if (mounted) setState(() => _pos = d);
      }),
    );
    _subs.add(
      _player.onDurationChanged.listen((d) {
        if (mounted) setState(() => _dur = d);
      }),
    );
    _subs.add(
      _player.onPlayerStateChanged.listen((s) {
        if (mounted) {
          setState(() => _playing = s == PlayerState.playing);
        }
      }),
    );
    _subs.add(
      _player.onPlayerComplete.listen((_) {
        if (mounted) {
          setState(() {
            _playing = false;
            _pos = Duration.zero;
          });
        }
      }),
    );
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player.pause();
    } else {
      await _player.play(UrlSource(widget.url));
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _dur.inMilliseconds;
    final progress = total == 0
        ? 0.0
        : (_pos.inMilliseconds / total).clamp(0.0, 1.0);
    final label = _playing || _pos > Duration.zero
        ? FlowUtils.durationText(_pos.inSeconds)
        : FlowUtils.durationText(_dur.inSeconds);
    return SizedBox(
      width: 238,
      child: Row(
        children: [
          FlowAvatar(
            name: widget.senderName,
            photo: widget.senderPhoto,
            radius: 19,
          ),
          SizedBox(width: 4),
          IconButton(
            onPressed: _toggle,
            icon: Icon(
              _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 30,
              color: widget.mine ? Colors.white : FlowColors.emeraldDeep,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Waveform is the bubble: bars tint by playback progress,
                // tap to seek. Speed chip sits inside the bubble below.
                GestureDetector(
                  onTapDown: total == 0
                      ? null
                      : (d) {
                          final box = context.findRenderObject() as RenderBox?;
                          final w = box?.size.width ?? 238;
                          final frac = (d.localPosition.dx / (w - 90)).clamp(
                            0.0,
                            1.0,
                          );
                          _player.seek(
                            Duration(milliseconds: (frac * total).round()),
                          );
                        },
                  child: SizedBox(
                    height: 34,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 28; i++)
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 1.1,
                              ),
                              height:
                                  7 +
                                  20 *
                                      ((i * 37 % 11) / 10) *
                                      (i % 5 == 0 ? 0.55 : 1.0),
                              decoration: BoxDecoration(
                                color: (i / 28) <= progress
                                    ? (widget.mine
                                          ? Colors.white
                                          : FlowColors.emerald)
                                    : (widget.mine
                                          ? Colors.white38
                                          : FlowColors.violet.withValues(
                                              alpha: 0.35,
                                            )),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: widget.mine
                            ? Colors.white.withValues(alpha: 0.85)
                            : FlowColors.muted,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      borderRadius: BorderRadius.circular(9),
                      onTap: () async {
                        _speed = _speed == 1.0
                            ? 1.5
                            : (_speed == 1.5 ? 2.0 : 1.0);
                        await _player.setPlaybackRate(_speed);
                        setState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: widget.mine
                              ? Colors.white24
                              : FlowColors.emerald.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          '${_speed}x',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: widget.mine
                                ? Colors.white
                                : FlowColors.emeraldDeep,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageViewer extends StatelessWidget {
  final String url;
  const _ImageViewer({required this.url});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_new_rounded),
            onPressed: () =>
                launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
          ),
        ],
      ),
      body: Center(child: InteractiveViewer(child: Image.network(url))),
    );
  }
}
