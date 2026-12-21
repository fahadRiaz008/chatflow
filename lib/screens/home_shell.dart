import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/session_controller.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../models/models.dart';
import '../services/chat_service.dart';
import 'calls_screens.dart' deferred as calls;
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
    (Icons.donut_large_outlined, Icons.donut_large_rounded, 'Status'),
    (Icons.call_outlined, Icons.call_rounded, 'Calls'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'You'),
  ];

  Widget _tabBody() {
    switch (index) {
      case 1:
        return const UpdatesTab();
      case 2:
        return DeferredWidget(
          load: calls.loadLibrary,
          builder: () => calls.CallsTab(),
        );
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
              ? [FlowThemes.current.navDark, FlowThemes.current.nav]
              : [FlowThemes.current.nav, FlowThemes.current.primaryDeep],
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

    // Web: slim icon rail + list pane + chat pane (+ right panel when
    // there is room) — deliberately not a WhatsApp-Web clone.
    final listPane = Scaffold(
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
    );
    return Scaffold(
      body: Row(
        children: [
          _iconRail(dark),
          SizedBox(width: 380, child: listPane),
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
                    // Moving wave lines stay in a bottom strip of this
                    // pane only, fading out at the top so they never
                    // climb up towards the chats list.
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 190,
                      child: IgnorePointer(
                        child: ShaderMask(
                          shaderCallback: (rect) => const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black],
                            stops: [0, 0.55],
                          ).createShader(rect),
                          blendMode: BlendMode.dstIn,
                          child: const FlowWaves(opacity: 0.14),
                        ),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CFlowIcon(size: 96),
                          const SizedBox(height: 22),
                          const Text(
                            'ChatFlow Web',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Pick a chat on the left, or start a new conversation.\nYour messages flow everywhere.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              height: 1.45,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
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
          if (MediaQuery.sizeOf(context).width >= 1440)
            Obx(() {
              final target = session.selectedChat.value;
              if (target == null) return const SizedBox.shrink();
              return _rightPanel(target);
            }),
        ],
      ),
    );
  }

  Widget _iconRail(bool dark) {
    return Container(
      width: 78,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: dark
              ? [FlowThemes.current.navDark, FlowThemes.current.nav]
              : [FlowThemes.current.nav, FlowThemes.current.primaryDeep],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 18),
            const CFlowIcon(size: 44),
            const SizedBox(height: 26),
            for (var i = 0; i < tabs.length; i++) ...[
              _railItem(i, tabs[i].$1, tabs[i].$2, tabs[i].$3),
              const SizedBox(height: 10),
            ],
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: FlowAvatar(
                name: session.myName,
                photo: session.myPhoto,
                radius: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _railItem(int i, IconData icon, IconData activeIcon, String label) {
    final selected = index == i;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => setState(() => index = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        width: 60,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? activeIcon : icon,
              color: selected ? FlowColors.emeraldDeep : Colors.white,
              size: 23,
            ),
            SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: selected ? FlowColors.emeraldDeep : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Contextual right panel (very wide web): members of the open chat.
  Widget _rightPanel(ChatTarget target) {
    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          left: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: StreamBuilder(
        stream: ChatService.chatDoc(target.chatId).snapshots(),
        builder: (context, snap) {
          final data = snap.data?.data() ?? const <String, dynamic>{};
          final participants = List<String>.from(
            data['participants'] as List? ?? const [],
          );
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                target.isGroup ? 'Group members' : 'About',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              for (final uid in participants)
                Builder(
                  builder: (_) {
                    final u = session.userOf(uid);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: FlowAvatar(
                        name: u.displayName,
                        photo: u.photo,
                        radius: 19,
                        online: u.online,
                      ),
                      title: Text(
                        uid == session.myUid ? 'You' : u.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(u.online ? 'online' : 'offline'),
                    );
                  },
                ),
              if (target.isGroup) ...[
                SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: FlowColors.flowGradient,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text(
                    'Vibe Room is at the top of this group — drop in and talk, no ringing.',
                    style: TextStyle(color: Colors.white, height: 1.35),
                  ),
                ),
              ],
            ],
          );
        },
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
                color: FlowColors.coral,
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
              SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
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
