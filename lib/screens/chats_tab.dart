import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/session_controller.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../core/widgets.dart';
import '../models/models.dart';
import '../services/chat_service.dart';
import 'call_launcher.dart';
import 'chat_screen.dart';
import 'auth_screens.dart';
import 'broadcast_screen.dart';
import 'group_screens.dart';

class ChatsTab extends StatefulWidget {
  final VoidCallback? onOpenSettings;
  const ChatsTab({super.key, this.onOpenSettings});
  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> {
  String query = '';
  int filter = 0; // 0 all, 1 unread, 2 groups

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Stack(
      children: [
        Column(
          children: [
            // Premium brand header: floating gradient capsule with the
            // theme-matched C icon, wordmark and glass action buttons.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      FlowThemes.current.nav,
                      FlowThemes.current.primaryDeep,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: FlowThemes.current.primary.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const CFlowIcon(size: 40),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ChatFlow',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: Colors.white,
                              height: 1.05,
                            ),
                          ),
                          Text(
                            'Chat. Call. Flow.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white70,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _HeaderGlassButton(
                      tooltip: 'Camera status',
                      icon: Icons.photo_camera_outlined,
                      onPressed: () => Get.to(() => const ContactsScreen()),
                    ),
                    const SizedBox(width: 6),
                    _HeaderGlassButton(
                      tooltip: 'More',
                      icon: Icons.more_vert,
                      onPressed: () =>
                          _modernMoreMenu(context, widget.onOpenSettings),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
              child: TextField(
                onChanged: (v) => setState(() => query = v.toLowerCase()),
                decoration: const InputDecoration(
                  hintText: 'Search chats',
                  prefixIcon: Icon(Icons.search_rounded),
                  isDense: true,
                ),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final (i, label) in ['All', 'Unread', 'Groups'].indexed)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(label),
                        selected: filter == i,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => filter = i),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<List<ChatSummary>>(
                stream: ChatService.chatsStream(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const _ChatSkeleton();
                  }
                  final all = (snap.data ?? const <ChatSummary>[])
                      .where((c) => !c.deletedFor(session.myUid))
                      .toList();
                  final archived = all
                      .where((c) => c.archivedFor(session.myUid))
                      .toList();
                  var chats = all
                      .where((c) => !c.archivedFor(session.myUid))
                      .toList();
                  if (filter == 1) {
                    chats = chats
                        .where((c) => c.unreadFor(session.myUid) > 0)
                        .toList();
                  } else if (filter == 2) {
                    chats = chats.where((c) => c.isGroup).toList();
                  }
                  if (query.isNotEmpty) {
                    chats = chats.where((c) {
                      final title = c.isGroup
                          ? c.groupName
                          : session
                                .userOf(c.otherUid(session.myUid))
                                .displayName;
                      return title.toLowerCase().contains(query) ||
                          c.lastMessage.toLowerCase().contains(query);
                    }).toList();
                  }
                  if (chats.isEmpty && archived.isEmpty) {
                    return EmptyState(
                      icon: Icons.forum_outlined,
                      title: filter == 0 && query.isEmpty
                          ? 'No chats yet'
                          : 'Nothing here',
                      subtitle: filter == 0 && query.isEmpty
                          ? 'Start a conversation with a friend or create a group.'
                          : 'Try a different search or filter.',
                      actionLabel: 'New chat',
                      onAction: () => Get.to(() => const ContactsScreen()),
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsets.only(bottom: 110),
                    itemCount: chats.length + (archived.isEmpty ? 0 : 1),
                    itemBuilder: (context, i) {
                      if (archived.isNotEmpty && i == 0) {
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: FlowColors.mintSoft,
                            child: Icon(
                              Icons.archive_outlined,
                              color: FlowColors.emeraldDeep,
                            ),
                          ),
                          title: const Text(
                            'Archived',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: UnreadBadge(
                            count: archived.fold(
                              0,
                              (s, c) => s + c.unreadFor(session.myUid),
                            ),
                          ),
                          onTap: () => Get.to(() => const ArchivedScreen()),
                        );
                      }
                      final chat = chats[i - (archived.isEmpty ? 0 : 1)];
                      return SoftReveal(
                        index: i,
                        child: ChatTile(chat: chat),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
        Positioned(
          right: 18,
          bottom: 88,
          child: FloatingActionButton(
            heroTag: 'newChatFab',
            backgroundColor: FlowColors.emerald,
            foregroundColor: Colors.white,
            tooltip: 'New chat',
            onPressed: () => Get.to(() => const ContactsScreen()),
            child: const Icon(Icons.chat_rounded),
          ),
        ),
      ],
    );
  }
}

class ChatTile extends StatelessWidget {
  final ChatSummary chat;
  const ChatTile({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    final myUid = session.myUid;
    final other = chat.isGroup ? null : session.userOf(chat.otherUid(myUid));
    final title = chat.isGroup ? chat.groupName : other!.displayName;
    final photo = chat.isGroup ? chat.groupPhoto : other!.photo;
    final unread = chat.unreadFor(myUid);
    final typing = chat.typingUids(myUid);
    final pinned = chat.pinnedFor(myUid);
    final muted = chat.mutedFor(myUid);
    final selected = session.selectedChat.value?.chatId == chat.chatId;

    final preview = typing.isNotEmpty
        ? (chat.isGroup
              ? '${session.userOf(typing.first).displayName} is typing…'
              : 'typing…')
        : chat.lastMessage.isEmpty
        ? 'Say hello 👋'
        : chat.lastMessage;

    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: EdgeInsets.fromLTRB(12, 3, 12, 3),
      decoration: BoxDecoration(
        color: selected
            ? Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: dark ? 0.18 : 0.08)
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.35)
              : Theme.of(
                  context,
                ).colorScheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 3,
          ),
          leading: FlowAvatar(
            name: title,
            photo: photo,
            radius: 26,
            online: other?.online ?? false,
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                FlowUtils.chatListTime(chat.lastTime),
                style: TextStyle(
                  fontSize: 12,
                  color: unread > 0 && !muted
                      ? FlowColors.emerald
                      : FlowColors.muted,
                  fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.normal,
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              children: [
                if (chat.lastSenderId == myUid && typing.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: Icon(
                      Icons.done_all_rounded,
                      size: 16,
                      color: FlowColors.tickBlue,
                    ),
                  ),
                Expanded(
                  child: Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: typing.isNotEmpty
                          ? FlowColors.emerald
                          : Theme.of(context).colorScheme.onSurface.withValues(
                              alpha: unread > 0 ? 0.9 : 0.6,
                            ),
                      fontWeight: unread > 0
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (muted)
                  const Padding(
                    padding: EdgeInsets.only(left: 5),
                    child: Icon(
                      Icons.volume_off_rounded,
                      size: 16,
                      color: FlowColors.muted,
                    ),
                  ),
                if (pinned)
                  const Padding(
                    padding: EdgeInsets.only(left: 5),
                    child: Icon(
                      Icons.push_pin_rounded,
                      size: 15,
                      color: FlowColors.muted,
                    ),
                  ),
                if (unread > 0)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: UnreadBadge(count: unread, muted: muted),
                  ),
              ],
            ),
          ),
          onTap: () {
            openChat(
              context,
              ChatTarget(
                chatId: chat.chatId,
                otherUid: chat.isGroup ? null : chat.otherUid(myUid),
                isGroup: chat.isGroup,
              ),
            );
          },
          onLongPress: () => _actions(context, title),
        ),
      ),
    );
  }

  void _actions(BuildContext context, String title) {
    final session = Get.find<SessionController>();
    final myUid = session.myUid;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            _tile(
              ctx,
              Icons.push_pin_outlined,
              chat.pinnedFor(myUid) ? 'Unpin chat' : 'Pin chat',
              () {
                ChatService.toggleChatFlag(
                  chat.chatId,
                  'pinnedBy',
                  !chat.pinnedFor(myUid),
                );
              },
            ),
            _tile(
              ctx,
              Icons.archive_outlined,
              chat.archivedFor(myUid) ? 'Unarchive chat' : 'Archive chat',
              () {
                ChatService.toggleChatFlag(
                  chat.chatId,
                  'archivedBy',
                  !chat.archivedFor(myUid),
                );
              },
            ),
            _tile(
              ctx,
              chat.mutedFor(myUid)
                  ? Icons.volume_up_outlined
                  : Icons.volume_off_outlined,
              chat.mutedFor(myUid)
                  ? 'Unmute notifications'
                  : 'Mute notifications',
              () {
                ChatService.toggleChatFlag(
                  chat.chatId,
                  'mutedBy',
                  !chat.mutedFor(myUid),
                );
              },
            ),
            if (chat.unreadFor(myUid) > 0)
              _tile(ctx, Icons.mark_chat_read_outlined, 'Mark as read', () {
                ChatService.markChatRead(chat.chatId);
              })
            else
              _tile(ctx, Icons.mark_chat_unread_outlined, 'Mark as unread', () {
                ChatService.markChatUnread(chat.chatId);
              }),
            _tile(ctx, Icons.delete_outline_rounded, 'Delete chat', () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (dctx) => AlertDialog(
                  title: const Text('Delete chat?'),
                  content: Text(
                    'This chat will be deleted for you. "$title" will still see it.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dctx, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dctx, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (ok == true) {
                await ChatService.deleteChatForMe(chat.chatId);
                if (session.selectedChat.value?.chatId == chat.chatId) {
                  session.selectedChat.value = null;
                }
              }
            }, danger: true),
          ],
        ),
      ),
    );
  }

  Widget _tile(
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
}

class ArchivedScreen extends StatelessWidget {
  const ArchivedScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Archived')),
      body: StreamBuilder<List<ChatSummary>>(
        stream: ChatService.chatsStream(),
        builder: (context, snap) {
          final chats = (snap.data ?? const <ChatSummary>[])
              .where(
                (c) =>
                    c.archivedFor(session.myUid) &&
                    !c.deletedFor(session.myUid),
              )
              .toList();
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (chats.isEmpty) {
            return const EmptyState(
              icon: Icons.archive_outlined,
              title: 'No archived chats',
              subtitle: 'Long-press a chat to archive it.',
            );
          }
          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (_, i) => ChatTile(chat: chats[i]),
          );
        },
      ),
    );
  }
}

class ContactsScreen extends StatefulWidget {
  final bool forCall;
  const ContactsScreen({super.key, this.forCall = false});
  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.forCall ? 'New call' : 'Select contact'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => query = v.toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Search name',
                prefixIcon: Icon(Icons.search_rounded),
                isDense: true,
              ),
            ),
          ),
          if (!widget.forCall)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: FlowColors.emerald,
                child: Icon(Icons.group_add_rounded, color: Colors.white),
              ),
              title: const Text(
                'New group',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () => Get.to(() => const CreateGroupScreen()),
            ),
          Expanded(
            child: Obx(() {
              final people =
                  session.users.values
                      .where((u) => u.uid != session.myUid)
                      .where(
                        (u) =>
                            query.isEmpty ||
                            u.displayName.toLowerCase().contains(query) ||
                            u.email.toLowerCase().contains(query),
                      )
                      .toList()
                    ..sort((a, b) => a.displayName.compareTo(b.displayName));
              if (people.isEmpty) {
                return const EmptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No contacts found',
                  subtitle:
                      'People who create a ChatFlow account will appear here.',
                );
              }
              return ListView.builder(
                itemCount: people.length,
                itemBuilder: (context, i) {
                  final u = people[i];
                  return SoftReveal(
                    index: i,
                    child: ListTile(
                      leading: FlowAvatar(
                        name: u.displayName,
                        photo: u.photo,
                        online: u.online,
                      ),
                      title: Text(
                        u.displayName,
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
                          IconButton(
                            tooltip: 'Audio call',
                            icon: Icon(
                              Icons.call_outlined,
                              color: FlowColors.emeraldDeep,
                            ),
                            onPressed: () => startCallAndOpen(
                              participantUids: [u.uid],
                              calleeName: u.displayName,
                              calleePhoto: u.photo,
                              video: false,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Video call',
                            icon: Icon(
                              Icons.videocam_outlined,
                              color: FlowColors.emeraldDeep,
                            ),
                            onPressed: () => startCallAndOpen(
                              participantUids: [u.uid],
                              calleeName: u.displayName,
                              calleePhoto: u.photo,
                              video: true,
                            ),
                          ),
                        ],
                      ),
                      onTap: widget.forCall
                          ? null
                          : () async {
                              await ChatService.ensureDirectChat(u.uid);
                              if (!context.mounted) return;
                              Navigator.pop(context);
                              openChat(
                                context,
                                ChatTarget.direct(session.myUid, u.uid),
                              );
                            },
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

class StarredScreen extends StatelessWidget {
  const StarredScreen({super.key});

  Future<List<(ChatSummary, Message)>> _load() async {
    final session = Get.find<SessionController>();
    final chats = await ChatService.chatsStream().first;
    final out = <(ChatSummary, Message)>[];
    for (final chat in chats) {
      final snap = await ChatService.messages(
        chat.chatId,
      ).where('starredBy', arrayContains: session.myUid).get();
      for (final d in snap.docs) {
        out.add((chat, Message(d.id, d.data())));
      }
    }
    out.sort(
      (a, b) => (b.$2.time?.millisecondsSinceEpoch ?? 0).compareTo(
        a.$2.time?.millisecondsSinceEpoch ?? 0,
      ),
    );
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Starred messages')),
      body: FutureBuilder<List<(ChatSummary, Message)>>(
        future: _load(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data ?? const [];
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.star_border_rounded,
              title: 'No starred messages',
              subtitle: 'Long-press any message and tap Star to save it here.',
            );
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) {
              final (chat, msg) = items[i];
              final title = chat.isGroup
                  ? chat.groupName
                  : session.userOf(chat.otherUid(session.myUid)).displayName;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: FlowColors.mintSoft,
                  child: Icon(Icons.star_rounded, color: FlowColors.amber),
                ),
                title: Text(
                  FlowUtils.previewForType(msg.type, msg.text),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '$title · ${msg.time == null ? '' : FlowUtils.chatListTime(msg.time)}',
                ),
                trailing: IconButton(
                  tooltip: 'Unstar',
                  icon: const Icon(Icons.star_rounded, color: FlowColors.amber),
                  onPressed: () async {
                    await ChatService.toggleStar(chat.chatId, msg.id, false);
                    (context as Element).markNeedsBuild();
                  },
                ),
                onTap: () => openChat(
                  context,
                  ChatTarget(
                    chatId: chat.chatId,
                    otherUid: chat.isGroup
                        ? null
                        : chat.otherUid(session.myUid),
                    isGroup: chat.isGroup,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ChatSkeleton extends StatefulWidget {
  const _ChatSkeleton();
  @override
  State<_ChatSkeleton> createState() => _ChatSkeletonState();
}

class _ChatSkeletonState extends State<_ChatSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => Opacity(
        opacity: 0.45 + _c.value * 0.4,
        child: ListView.builder(
          itemCount: 8,
          itemBuilder: (_, i) => ListTile(
            leading: CircleAvatar(radius: 26, backgroundColor: base),
            title: Container(
              height: 14,
              width: 130,
              decoration: BoxDecoration(
                color: base,
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            subtitle: Container(
              height: 12,
              margin: const EdgeInsets.only(top: 7, right: 70),
              decoration: BoxDecoration(
                color: base,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderGlassButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  const _HeaderGlassButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: Colors.white, size: 22),
        onPressed: onPressed,
      ),
    );
  }
}

Future<void> _confirmLogout(BuildContext context) async {
  final session = Get.find<SessionController>();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Log out?'),
      content: const Text('You will need to log in again to chat.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Log out'),
        ),
      ],
    ),
  );
  if (ok == true) {
    await session.logout();
    Get.offAll(() => const WelcomeScreen());
  }
}

/// Dribbble-style floating glass menu card (replaces default popup).
Future<void> _modernMoreMenu(
  BuildContext context,
  VoidCallback? onOpenSettings,
) async {
  final palette = FlowThemes.current;
  final dark = Theme.of(context).brightness == Brightness.dark;
  final choice = await showGeneralDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Menu',
    barrierColor: Colors.black.withValues(alpha: 0.25),
    transitionDuration: const Duration(milliseconds: 220),
    transitionBuilder: (_, anim, _, child) => FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0.06, -0.04),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
    pageBuilder: (ctx, _, _) => Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 76, 16, 16),
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 264,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (dark ? palette.darkSurface : Colors.white).withValues(
                alpha: 0.94,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: dark ? 0.12 : 0.6),
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.primaryDeep.withValues(alpha: 0.28),
                  blurRadius: 32,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (value, icon, label) in [
                  ('group', Icons.group_add_rounded, 'New group'),
                  ('broadcast', Icons.campaign_rounded, 'New broadcast'),
                  ('starred', Icons.star_rounded, 'Starred messages'),
                  ('archived', Icons.archive_rounded, 'Archived'),
                  ('settings', Icons.settings_rounded, 'Settings'),
                ])
                  ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [palette.primary, palette.gradientEnd],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: Colors.white, size: 18),
                    ),
                    title: Text(
                      label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    onTap: () => Navigator.pop(ctx, value),
                  ),
                const Divider(height: 14),
                ListTile(
                  dense: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: FlowColors.danger.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.logout,
                      color: FlowColors.danger,
                      size: 18,
                    ),
                  ),
                  title: const Text(
                    'Log out',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: FlowColors.danger,
                    ),
                  ),
                  onTap: () => Navigator.pop(ctx, 'logout'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  if (!context.mounted || choice == null) return;
  switch (choice) {
    case 'group':
      Get.to(() => const CreateGroupScreen());
      break;
    case 'broadcast':
      Get.to(() => const BroadcastScreen());
      break;
    case 'starred':
      Get.to(() => const StarredScreen());
      break;
    case 'archived':
      Get.to(() => const ArchivedScreen());
      break;
    case 'settings':
      onOpenSettings?.call();
      break;
    case 'logout':
      _confirmLogout(context);
      break;
  }
}
