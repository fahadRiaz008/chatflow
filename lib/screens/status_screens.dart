import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/session_controller.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../core/widgets.dart';
import '../models/models.dart';
import '../services/cloudinary_service.dart';

class StatusService {
  static CollectionReference<Map<String, dynamic>> get col =>
      FirebaseFirestore.instance.collection('status');

  static Stream<List<StatusItem>> stream() {
    return col
        .where('expiresAt', isGreaterThan: Timestamp.now())
        .snapshots()
        .map((s) {
      final list = s.docs
          .map((d) => StatusItem(d.id, d.data()))
          .where((i) => !i.expired)
          .toList();
      list.sort((a, b) => (b.createdAt?.millisecondsSinceEpoch ?? 0)
          .compareTo(a.createdAt?.millisecondsSinceEpoch ?? 0));
      return list;
    });
  }

  static Future<void> post({
    required String uid,
    required String name,
    required String photo,
    required String type,
    String text = '',
    String imageUrl = '',
    int bgColor = 0xFF4F46E5,
  }) async {
    final now = DateTime.now();
    await col.add({
      'uid': uid,
      'name': name,
      'photo': photo,
      'type': type,
      'text': text,
      'imageUrl': imageUrl,
      'bgColor': bgColor,
      'createdAt': Timestamp.fromDate(now),
      'expiresAt': Timestamp.fromDate(now.add(const Duration(hours: 24))),
      'viewers': <String>[],
    });
  }
}

class UpdatesTab extends StatelessWidget {
  const UpdatesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Column(children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 12, 6),
        child: Row(children: [
          Expanded(
            child: Text('Updates',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4)),
          ),
        ]),
      ),
      Expanded(
        child: StreamBuilder<List<StatusItem>>(
          stream: StatusService.stream(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final items = snap.data ?? const <StatusItem>[];
            final mine = items.where((i) => i.uid == session.myUid).toList();
            final byUser = <String, List<StatusItem>>{};
            for (final item in items.where((i) => i.uid != session.myUid)) {
              byUser.putIfAbsent(item.uid, () => []).add(item);
            }
            final recent = <MapEntry<String, List<StatusItem>>>[];
            final viewed = <MapEntry<String, List<StatusItem>>>[];
            for (final e in byUser.entries) {
              final seenAll =
                  e.value.every((i) => i.viewers.contains(session.myUid));
              (seenAll ? viewed : recent).add(e);
            }

            return ListView(
              padding: const EdgeInsets.only(bottom: 110),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Text('Status',
                      style: TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700)),
                ),
                ListTile(
                  leading: Stack(children: [
                    FlowAvatar(
                      name: session.myName,
                      photo: session.myPhoto,
                      radius: 26,
                      showRing: mine.isNotEmpty,
                    ),
                    if (mine.isEmpty)
                      const Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: FlowColors.emerald,
                          child: Icon(Icons.add_rounded,
                              color: Colors.white, size: 15),
                        ),
                      ),
                  ]),
                  title: const Text('My status',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(mine.isEmpty
                      ? 'Tap to add status update'
                      : '${mine.length} update${mine.length == 1 ? '' : 's'} · tap to view'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                      tooltip: 'Text status',
                      icon: const Icon(Icons.edit_rounded,
                          color: FlowColors.emeraldDeep),
                      onPressed: () => Get.to(() => const TextStatusComposer()),
                    ),
                    IconButton(
                      tooltip: 'Photo status',
                      icon: const Icon(Icons.photo_camera_rounded,
                          color: FlowColors.emeraldDeep),
                      onPressed: () => _photoStatus(session),
                    ),
                  ]),
                  onTap: mine.isEmpty
                      ? () => Get.to(() => const TextStatusComposer())
                      : () => Get.to(() => StatusViewer(
                          items: mine.reversed.toList(), isMine: true)),
                ),
                if (recent.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 14, 20, 4),
                    child: Text('Recent updates',
                        style: TextStyle(
                            color: FlowColors.muted,
                            fontWeight: FontWeight.w600)),
                  ),
                  for (final e in recent) _statusTile(context, session, e),
                ],
                if (viewed.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 14, 20, 4),
                    child: Text('Viewed updates',
                        style: TextStyle(
                            color: FlowColors.muted,
                            fontWeight: FontWeight.w600)),
                  ),
                  for (final e in viewed)
                    _statusTile(context, session, e, seen: true),
                ],
                if (recent.isEmpty && viewed.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 36),
                    child: EmptyState(
                      icon: Icons.donut_large_rounded,
                      title: 'No status updates',
                      subtitle:
                          'Status updates from your contacts appear here for 24 hours.',
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ]);
  }

  Widget _statusTile(BuildContext context, SessionController session,
      MapEntry<String, List<StatusItem>> e,
      {bool seen = false}) {
    final user = session.userOf(e.key);
    final latest = e.value.first;
    return ListTile(
      leading: FlowAvatar(
        name: user.displayName,
        photo: user.photo,
        radius: 26,
        showRing: true,
        ringSeen: seen,
      ),
      title: Text(user.displayName,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        latest.createdAt == null
            ? ''
            : '${FlowUtils.chatListTime(latest.createdAt)}, ${FlowUtils.timeOfDay(latest.createdAt!)}',
      ),
      onTap: () => Get.to(
          () => StatusViewer(items: e.value.reversed.toList())),
    );
  }

  Future<void> _photoStatus(SessionController session) async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    try {
      flowSnack('Posting status', 'Uploading your photo…');
      final url = await CloudinaryService.upload(
        bytes: await picked.readAsBytes(),
        fileName: picked.name,
        type: 'image',
      );
      await StatusService.post(
        uid: session.myUid,
        name: session.myName,
        photo: session.myPhoto,
        type: 'image',
        imageUrl: url,
      );
      flowSnack('Status posted', 'Your photo status is live for 24 hours.');
    } catch (e) {
      flowSnack('Status failed', '$e', error: true);
    }
  }
}

class TextStatusComposer extends StatefulWidget {
  const TextStatusComposer({super.key});
  @override
  State<TextStatusComposer> createState() => _TextStatusComposerState();
}

class _TextStatusComposerState extends State<TextStatusComposer> {
  final ctrl = TextEditingController();
  int colorIndex = 0;
  bool busy = false;
  static const colors = [
    Color(0xFF4F46E5),
    Color(0xFF7C5CFC),
    Color(0xFFFF6B6B),
    Color(0xFF2D9CDB),
    Color(0xFFF5A623),
    Color(0xFF17172B),
    Color(0xFFEB5757),
    Color(0xFF6366F1),
  ];

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    if (ctrl.text.trim().isEmpty) return;
    setState(() => busy = true);
    final session = Get.find<SessionController>();
    try {
      await StatusService.post(
        uid: session.myUid,
        name: session.myName,
        photo: session.myPhoto,
        type: 'text',
        text: ctrl.text.trim(),
        bgColor: colors[colorIndex].toARGB32(),
      );
      Get.back();
      flowSnack('Status posted', 'Your status is live for 24 hours.');
    } catch (e) {
      flowSnack('Status failed', '$e', error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors[colorIndex],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 34),
                child: TextField(
                  controller: ctrl,
                  autofocus: true,
                  maxLines: null,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      height: 1.3),
                  decoration: const InputDecoration(
                    hintText: 'Type a status',
                    hintStyle: TextStyle(color: Colors.white54, fontSize: 30),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              children: [
                for (var i = 0; i < colors.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => colorIndex = i),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: colors[i],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colorIndex == i
                                ? Colors.white
                                : Colors.white38,
                            width: colorIndex == i ? 3 : 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: FlowColors.tealDark),
                onPressed: busy ? null : _post,
                icon: const Icon(Icons.send_rounded),
                label: Text(busy ? 'Posting…' : 'Post status'),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class StatusViewer extends StatefulWidget {
  final List<StatusItem> items;
  final bool isMine;
  const StatusViewer({super.key, required this.items, this.isMine = false});
  @override
  State<StatusViewer> createState() => _StatusViewerState();
}

class _StatusViewerState extends State<StatusViewer>
    with SingleTickerProviderStateMixin {
  int index = 0;
  late final AnimationController _progress = AnimationController(
      vsync: this, duration: const Duration(seconds: 5));

  StatusItem get item => widget.items[index];

  @override
  void initState() {
    super.initState();
    _progress.addStatusListener((s) {
      if (s == AnimationStatus.completed) _next();
    });
    _start();
  }

  void _start() {
    _progress.forward(from: 0);
    _markViewed();
  }

  Future<void> _markViewed() async {
    if (widget.isMine) return;
    final session = Get.find<SessionController>();
    try {
      await StatusService.col.doc(item.id).update({
        'viewers': FieldValue.arrayUnion([session.myUid]),
      });
    } catch (_) {}
  }

  void _next() {
    if (index >= widget.items.length - 1) {
      Get.back();
      return;
    }
    setState(() => index++);
    _start();
  }

  void _prev() {
    if (index == 0) {
      _start();
      return;
    }
    setState(() => index--);
    _start();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    final user = session.userOf(item.uid);
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTapDown: (d) {
          final w = MediaQuery.sizeOf(context).width;
          if (d.globalPosition.dx < w * 0.32) {
            _prev();
          } else {
            _next();
          }
        },
        onLongPressStart: (_) => _progress.stop(),
        onLongPressEnd: (_) => _progress.forward(),
        child: Stack(fit: StackFit.expand, children: [
          if (item.type == 'image')
            Image.network(item.imageUrl, fit: BoxFit.contain)
          else
            Container(
              color: Color(item.bgColor),
              padding: const EdgeInsets.symmetric(horizontal: 34),
              child: Center(
                child: Text(
                  item.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      height: 1.32),
                ),
              ),
            ),
          SafeArea(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Row(children: [
                  for (var i = 0; i < widget.items.length; i++)
                    Expanded(
                      child: Container(
                        height: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: Colors.white30,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: i < index
                            ? Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              )
                            : i == index
                                ? AnimatedBuilder(
                                    animation: _progress,
                                    builder: (_, __) => FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: _progress.value,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(3),
                                        ),
                                      ),
                                    ),
                                  )
                                : null,
                      ),
                    ),
                ]),
              ),
              ListTile(
                leading: FlowAvatar(
                    name: user.displayName, photo: user.photo, radius: 20),
                title: Text(widget.isMine ? 'My status' : user.displayName,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
                subtitle: Text(
                  item.createdAt == null
                      ? ''
                      : '${FlowUtils.chatListTime(item.createdAt)}, ${FlowUtils.timeOfDay(item.createdAt!)}',
                  style: const TextStyle(color: Colors.white70),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Get.back(),
                ),
              ),
              const Spacer(),
              if (widget.isMine)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
                  child: Row(children: [
                    const Icon(Icons.visibility_outlined, color: Colors.white),
                    const SizedBox(width: 8),
                    Text('${item.viewers.length} views',
                        style: const TextStyle(color: Colors.white)),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () async {
                        await StatusService.col.doc(item.id).delete();
                        flowSnack('Deleted', 'Status deleted.');
                        if (widget.items.length <= 1) {
                          Get.back();
                        } else {
                          _next();
                        }
                      },
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: Colors.white),
                      label: const Text('Delete',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ]),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
