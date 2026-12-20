import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/session_controller.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../services/chat_service.dart';
import 'calls_screens.dart';
import 'chat_screen.dart';
import 'chats_tab.dart';
import 'settings_screens.dart';
import 'status_screens.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  final session = Get.find<SessionController>();

  static const tabs = [
    (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'Chats'),
    (Icons.donut_large_outlined, Icons.donut_large_rounded, 'Updates'),
    (Icons.call_outlined, Icons.call_rounded, 'Calls'),
    (Icons.settings_outlined, Icons.settings_rounded, 'Settings'),
  ];

  Widget _tabBody() {
    switch (index) {
      case 1:
        return const UpdatesTab();
      case 2:
        return const CallsTab();
      case 3:
        return const SettingsTab();
      default:
        return ChatsTab(onOpenSettings: () => setState(() => index = 3));
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final nav = Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: dark
              ? const [Color(0xFF232442), Color(0xFF2E1065)]
              : const [Color(0xFF4F46E5), Color(0xFF7C3AED)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < tabs.length; i++)
            _navItem(i, tabs[i].$1, tabs[i].$2, tabs[i].$3),
        ],
      ),
    );

    final leftPane = Scaffold(
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.035),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: KeyedSubtree(key: ValueKey(index), child: _tabBody()),
        ),
      ),
      bottomNavigationBar: SafeArea(top: false, child: nav),
    );

    if (!wide) return leftPane;

    // WhatsApp-Web style two-pane layout.
    return Scaffold(
      body: Row(
        children: [
          SizedBox(width: 400, child: leftPane),
          VerticalDivider(
            width: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          Expanded(
            child: Obx(() {
              final target = session.selectedChat.value;
              if (target == null) {
                return Stack(
                  children: [
                    const Positioned.fill(child: FlowWaves(opacity: 0.16)),
                    const EmptyState(
                      icon: Icons.forum_rounded,
                      title: 'ChatFlow Web',
                      subtitle:
                          'Pick a chat on the left, or start a new conversation.\nYour messages flow everywhere.',
                    ),
                  ],
                );
              }
              return ChatScreen(
                key: ValueKey(target.chatId),
                target: target,
                embedded: true,
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _navItem(int i, IconData icon, IconData activeIcon, String label) {
    final selected = index == i;
    Widget badge = const SizedBox.shrink();
    if (i == 0) {
      badge = StreamBuilder(
        stream: ChatService.chatsStream(),
        builder: (context, snap) {
          final total = (snap.data ?? const [])
              .where((c) => !c.mutedFor(session.myUid))
              .fold<int>(0, (s, c) => s + c.unreadFor(session.myUid));
          if (total == 0) return const SizedBox.shrink();
          return Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                total > 99 ? '99+' : '$total',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          );
        },
      );
    }
    return InkWell(
      borderRadius: BorderRadius.circular(26),
      onTap: () => setState(() => index = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 18 : 13,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  selected ? activeIcon : icon,
                  color: selected ? FlowColors.emeraldDeep : Colors.white,
                  size: 23,
                ),
                badge,
              ],
            ),
            if (selected) ...[
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(
                  color: FlowColors.emeraldDeep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
