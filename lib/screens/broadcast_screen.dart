import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/session_controller.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../core/widgets.dart';
import '../models/models.dart';
import '../services/chat_service.dart';

/// WhatsApp-style broadcast: pick people, write once, everyone gets it
/// as a normal 1-to-1 message in their own chat.
class BroadcastScreen extends StatefulWidget {
  const BroadcastScreen({super.key});

  @override
  State<BroadcastScreen> createState() => _BroadcastScreenState();
}

class _BroadcastScreenState extends State<BroadcastScreen> {
  final selected = <String>{};
  final textCtrl = TextEditingController();
  bool sending = false;

  @override
  void dispose() {
    textCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = textCtrl.text.trim();
    if (selected.isEmpty || text.isEmpty || sending) return;
    setState(() => sending = true);
    final session = Get.find<SessionController>();
    var sent = 0;
    for (final uid in selected) {
      try {
        await ChatService.ensureDirectChat(uid);
        await ChatService.sendMessage(
          target: ChatTarget(
            chatId: FlowUtils.directChatId(session.myUid, uid),
            otherUid: uid,
          ),
          participants: [session.myUid, uid],
          senderName: session.myName,
          text: text,
        );
        sent++;
      } catch (_) {}
    }
    if (!mounted) return;
    Get.back();
    flowSnack(
      'Broadcast sent',
      'Message sent to $sent ${sent == 1 ? 'person' : 'people'}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    final palette = FlowThemes.current;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'New broadcast',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              selected.isEmpty
                  ? 'Select people'
                  : '${selected.length} selected',
              style: const TextStyle(fontSize: 12.5),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<Map<String, AppUser>>(
              stream: ChatService.usersStream(),
              builder: (context, snap) {
                final users =
                    (snap.data ?? const <String, AppUser>{}).values
                        .where((u) => u.uid != session.myUid)
                        .toList()
                      ..sort((a, b) => a.displayName.compareTo(b.displayName));
                if (users.isEmpty) {
                  return const EmptyState(
                    icon: Icons.campaign_outlined,
                    title: 'No contacts yet',
                    subtitle: 'People who join ChatFlow will appear here.',
                  );
                }
                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, i) {
                    final user = users[i];
                    final on = selected.contains(user.uid);
                    return ListTile(
                      leading: Stack(
                        children: [
                          FlowAvatar(
                            name: user.displayName,
                            photo: user.photo,
                            radius: 24,
                            online: user.online,
                          ),
                          if (on)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: palette.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                      title: Text(
                        user.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        user.about,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Checkbox(
                        value: on,
                        activeColor: palette.primary,
                        onChanged: (_) => setState(() {
                          on
                              ? selected.remove(user.uid)
                              : selected.add(user.uid);
                        }),
                      ),
                      onTap: () => setState(() {
                        on ? selected.remove(user.uid) : selected.add(user.uid);
                      }),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: textCtrl,
                      minLines: 1,
                      maxLines: 4,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Broadcast message…',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed:
                        selected.isEmpty ||
                            textCtrl.text.trim().isEmpty ||
                            sending
                        ? null
                        : _send,
                    icon: sending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.campaign_rounded),
                    label: const Text('Send'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
