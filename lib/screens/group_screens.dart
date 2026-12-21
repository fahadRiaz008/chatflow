import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/session_controller.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../core/widgets.dart';
import '../models/models.dart';
import '../services/chat_service.dart';
import '../services/cloudinary_service.dart';
import 'call_launcher.dart';
import 'chat_screen.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});
  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final nameCtrl = TextEditingController();
  final searchCtrl = TextEditingController();
  final Set<String> selected = {};
  String query = '';
  bool busy = false;

  @override
  void dispose() {
    nameCtrl.dispose();
    searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (nameCtrl.text.trim().isEmpty) {
      flowSnack('Group name needed', 'Give your group a name.', error: true);
      return;
    }
    if (selected.isEmpty) {
      flowSnack('Add members', 'Select at least one member.', error: true);
      return;
    }
    setState(() => busy = true);
    try {
      final id = await ChatService.createGroup(
        name: nameCtrl.text.trim(),
        memberUids: selected.toList(),
      );
      Get.off(() => ChatScreen(target: ChatTarget(chatId: id, isGroup: true)));
    } catch (e) {
      flowSnack('Could not create group', '$e', error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Scaffold(
      appBar: AppBar(title: const Text('New group')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
            child: TextField(
              controller: nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Group name',
                prefixIcon: Icon(Icons.groups_rounded),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
            child: TextField(
              controller: searchCtrl,
              onChanged: (v) => setState(() => query = v.toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Search people',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          if (selected.isNotEmpty)
            SizedBox(
              height: 64,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  for (final uid in selected)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Chip(
                        avatar: FlowAvatar(
                          name: session.userOf(uid).displayName,
                          photo: session.userOf(uid).photo,
                          radius: 13,
                        ),
                        label: Text(session.userOf(uid).displayName),
                        onDeleted: () => setState(() => selected.remove(uid)),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: Obx(() {
              final people =
                  session.users.values
                      .where((u) => u.uid != session.myUid)
                      .where(
                        (u) =>
                            query.isEmpty ||
                            u.displayName.toLowerCase().contains(query),
                      )
                      .toList()
                    ..sort((a, b) => a.displayName.compareTo(b.displayName));
              if (people.isEmpty) {
                return const EmptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No people found',
                  subtitle: 'Registered ChatFlow users will appear here.',
                );
              }
              return ListView.builder(
                itemCount: people.length,
                itemBuilder: (context, i) {
                  final u = people[i];
                  final checked = selected.contains(u.uid);
                  return ListTile(
                    leading: FlowAvatar(
                      name: u.displayName,
                      photo: u.photo,
                      online: u.online,
                    ),
                    title: Text(
                      u.displayName,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      u.about,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Checkbox(
                      value: checked,
                      activeColor: FlowColors.emerald,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      onChanged: (_) => setState(
                        () => checked
                            ? selected.remove(u.uid)
                            : selected.add(u.uid),
                      ),
                    ),
                    onTap: () => setState(
                      () => checked
                          ? selected.remove(u.uid)
                          : selected.add(u.uid),
                    ),
                  );
                },
              );
            }),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: busy ? null : _create,
                  icon: const Icon(Icons.group_add_rounded),
                  label: Text(
                    busy
                        ? 'Creating…'
                        : 'Create group${selected.isEmpty ? '' : ' (${selected.length + 1} members)'}',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GroupInfoScreen extends StatelessWidget {
  final String chatId;
  const GroupInfoScreen({super.key, required this.chatId});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Group info')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: ChatService.chatDoc(chatId).snapshots(),
        builder: (context, snap) {
          final data = snap.data?.data();
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final chat = ChatSummary(chatId, data);
          final isAdmin = chat.admins.contains(session.myUid);
          final members = chat.participants;
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              const SizedBox(height: 18),
              Center(
                child: FlowAvatar(
                  name: chat.groupName,
                  photo: chat.groupPhoto,
                  radius: 52,
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  chat.groupName,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Center(
                child: Text(
                  'Group · ${members.length} members',
                  style: const TextStyle(color: FlowColors.muted),
                ),
              ),
              if ((data['groupAbout'] ?? '').toString().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 10, 28, 0),
                  child: Text(
                    data['groupAbout'].toString(),
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _actionBtn(Icons.call_outlined, 'Audio', () {
                    startCallAndOpen(
                      participantUids: members
                          .where((m) => m != session.myUid)
                          .toList(),
                      calleeName: chat.groupName,
                      calleePhoto: chat.groupPhoto,
                      video: false,
                      isGroup: true,
                      groupName: chat.groupName,
                    );
                  }),
                  const SizedBox(width: 14),
                  _actionBtn(Icons.videocam_outlined, 'Video', () {
                    startCallAndOpen(
                      participantUids: members
                          .where((m) => m != session.myUid)
                          .toList(),
                      calleeName: chat.groupName,
                      calleePhoto: chat.groupPhoto,
                      video: true,
                      isGroup: true,
                      groupName: chat.groupName,
                    );
                  }),
                  if (isAdmin) ...[
                    const SizedBox(width: 14),
                    _actionBtn(
                      Icons.edit_outlined,
                      'Edit',
                      () => _editGroup(context, chat),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${members.length} members',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (isAdmin)
                      TextButton.icon(
                        onPressed: () => _addMembers(context, chat),
                        icon: const Icon(Icons.person_add_alt_1_rounded),
                        label: const Text('Add'),
                      ),
                  ],
                ),
              ),
              for (final uid in members)
                Obx(() {
                  final u = session.userOf(uid);
                  final memberAdmin = chat.admins.contains(uid);
                  return ListTile(
                    leading: FlowAvatar(
                      name: u.displayName,
                      photo: u.photo,
                      online: u.online,
                    ),
                    title: Text(
                      uid == session.myUid ? 'You' : u.displayName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      u.online ? 'online' : u.about,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (memberAdmin)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: FlowColors.mintSoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Admin',
                              style: TextStyle(
                                color: FlowColors.emeraldDeep,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (isAdmin && uid != session.myUid)
                          PopupMenuButton<String>(
                            onSelected: (v) => _memberAction(v, chat, uid),
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'admin',
                                child: Text(
                                  memberAdmin
                                      ? 'Dismiss as admin'
                                      : 'Make group admin',
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'remove',
                                child: Text('Remove'),
                              ),
                            ],
                          ),
                      ],
                    ),
                  );
                }),
              const Divider(height: 36),
              ListTile(
                leading: const Icon(
                  Icons.exit_to_app_rounded,
                  color: FlowColors.danger,
                ),
                title: const Text(
                  'Exit group',
                  style: TextStyle(color: FlowColors.danger),
                ),
                onTap: () => _leave(context, chat),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: FlowColors.mintSoft,
          shape: CircleBorder(),
          child: InkWell(
            customBorder: CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(15),
              child: Icon(icon, color: FlowColors.emeraldDeep, size: 24),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  Future<void> _memberAction(
    String action,
    ChatSummary chat,
    String uid,
  ) async {
    if (action == 'remove') {
      await ChatService.chatDoc(chat.chatId).update({
        'participants': FieldValue.arrayRemove([uid]),
        'admins': FieldValue.arrayRemove([uid]),
      });
      flowSnack('Removed', 'Member removed from the group.');
    } else if (action == 'admin') {
      final isAdmin = chat.admins.contains(uid);
      await ChatService.chatDoc(chat.chatId).update({
        'admins': isAdmin
            ? FieldValue.arrayRemove([uid])
            : FieldValue.arrayUnion([uid]),
      });
    }
  }

  Future<void> _addMembers(BuildContext context, ChatSummary chat) async {
    final session = Get.find<SessionController>();
    final candidates = session.users.values
        .where((u) => !chat.participants.contains(u.uid))
        .toList();
    if (candidates.isEmpty) {
      flowSnack('Everyone is here', 'All users are already in this group.');
      return;
    }
    final picked = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final sel = <String>{};
        return StatefulBuilder(
          builder: (ctx, setSheet) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text(
                    'Add members',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final u in candidates)
                        CheckboxListTile(
                          value: sel.contains(u.uid),
                          activeColor: FlowColors.emerald,
                          secondary: FlowAvatar(
                            name: u.displayName,
                            photo: u.photo,
                          ),
                          title: Text(u.displayName),
                          onChanged: (_) => setSheet(
                            () => sel.contains(u.uid)
                                ? sel.remove(u.uid)
                                : sel.add(u.uid),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(ctx, sel),
                      child: const Text('Add selected'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null || picked.isEmpty) return;
    await ChatService.chatDoc(
      chat.chatId,
    ).update({'participants': FieldValue.arrayUnion(picked.toList())});
    flowSnack('Members added', '${picked.length} member(s) added.');
  }

  Future<void> _editGroup(BuildContext context, ChatSummary chat) async {
    final nameCtrl = TextEditingController(text: chat.groupName);
    final aboutCtrl = TextEditingController(
      text: (chat.data['groupAbout'] ?? '') as String,
    );
    String? newPhotoUrl;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 8,
          bottom: MediaQuery.viewInsetsOf(ctx).bottom + 22,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Edit group',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Group name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: aboutCtrl,
              decoration: const InputDecoration(labelText: 'Group about'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Change group photo'),
              onPressed: () async {
                final picked = await ImagePicker().pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 82,
                );
                if (picked == null) return;
                try {
                  newPhotoUrl = await CloudinaryService.upload(
                    bytes: await picked.readAsBytes(),
                    fileName: picked.name,
                    type: 'image',
                  );
                  flowSnack('Photo ready', 'Tap Save to apply the new photo.');
                } catch (e) {
                  flowSnack('Upload failed', '$e', error: true);
                }
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  await ChatService.chatDoc(chat.chatId).update({
                    'groupName': nameCtrl.text.trim(),
                    'groupAbout': aboutCtrl.text.trim(),
                    'groupPhoto': ?newPhotoUrl,
                  });
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _leave(BuildContext context, ChatSummary chat) async {
    final session = Get.find<SessionController>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Exit group?'),
        content: Text(
          'You will stop receiving messages from "${chat.groupName}".',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ChatService.chatDoc(chat.chatId).update({
      'participants': FieldValue.arrayRemove([session.myUid]),
      'admins': FieldValue.arrayRemove([session.myUid]),
    });
    Get.back(); // group info
    Get.back(); // chat
    flowSnack('Left group', 'You exited "${chat.groupName}".');
  }
}

class ContactInfoScreen extends StatelessWidget {
  final String uid;
  final String chatId;
  const ContactInfoScreen({super.key, required this.uid, required this.chatId});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Contact info')),
      body: StreamBuilder<AppUser>(
        stream: ChatService.userStream(uid),
        builder: (context, snap) {
          final u = snap.data ?? session.userOf(uid);
          final showPhoto = u.privacyFlag('photo');
          final showAbout = u.privacyFlag('about');
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              const SizedBox(height: 18),
              Center(
                child: FlowAvatar(
                  name: u.displayName,
                  photo: showPhoto ? u.photo : '',
                  radius: 52,
                  online: u.online,
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  u.displayName,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Center(
                child: Text(
                  FlowUtils.lastSeenText(
                    online: u.online,
                    lastSeen: u.lastSeen,
                    privacyAllows: u.privacyFlag('lastSeen'),
                  ),
                  style: const TextStyle(color: FlowColors.muted),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _btn(
                    Icons.chat_bubble_outline_rounded,
                    'Message',
                    () => Get.back(),
                  ),
                  const SizedBox(width: 14),
                  _btn(Icons.call_outlined, 'Audio', () {
                    startCallAndOpen(
                      participantUids: [uid],
                      calleeName: u.displayName,
                      calleePhoto: u.photo,
                      video: false,
                    );
                  }),
                  const SizedBox(width: 14),
                  _btn(Icons.videocam_outlined, 'Video', () {
                    startCallAndOpen(
                      participantUids: [uid],
                      calleeName: u.displayName,
                      calleePhoto: u.photo,
                      video: true,
                    );
                  }),
                ],
              ),
              const SizedBox(height: 24),
              if (showAbout)
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('About'),
                  subtitle: Text(u.about),
                ),
              ListTile(
                leading: const Icon(Icons.mail_outline_rounded),
                title: const Text('Email'),
                subtitle: Text(u.email),
              ),
              Divider(height: 36),
              Obx(() {
                final isBlocked = session.blocked.contains(uid);
                return ListTile(
                  leading: Icon(
                    Icons.block_rounded,
                    color: isBlocked
                        ? FlowColors.emeraldDeep
                        : FlowColors.danger,
                  ),
                  title: Text(
                    isBlocked ? 'Unblock' : 'Block',
                    style: TextStyle(
                      color: isBlocked
                          ? FlowColors.emeraldDeep
                          : FlowColors.danger,
                    ),
                  ),
                  onTap: () async {
                    if (isBlocked) {
                      await ChatService.unblock(uid);
                      flowSnack(
                        'Unblocked',
                        '${u.displayName} can message you again.',
                      );
                    } else {
                      await ChatService.block(uid);
                      flowSnack(
                        'Blocked',
                        '${u.displayName} has been blocked.',
                      );
                    }
                  },
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _btn(IconData icon, String label, VoidCallback onTap) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: FlowColors.mintSoft,
          shape: CircleBorder(),
          child: InkWell(
            customBorder: CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(15),
              child: Icon(icon, color: FlowColors.emeraldDeep, size: 24),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}
