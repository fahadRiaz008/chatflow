import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/session_controller.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../services/chat_service.dart';
import '../services/cloudinary_service.dart';
import 'auth_screens.dart';
import 'chats_tab.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 12, 6),
          child: Text(
            'Settings',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
        ),
        Obx(() {
          final me = session.me.value;
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 8,
            ),
            leading: FlowAvatar(
              name: session.myName,
              photo: session.myPhoto,
              radius: 30,
            ),
            title: Text(
              session.myName,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              me?.about ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Icon(
              Icons.qr_code_2_rounded,
              color: FlowColors.emeraldDeep,
            ),
            onTap: () => Get.to(() => const EditProfileScreen()),
          );
        }),
        const Divider(),
        _tile(
          Icons.person_outline_rounded,
          'Profile',
          'Name, photo and about',
          () => Get.to(() => const EditProfileScreen()),
        ),
        _tile(
          Icons.lock_outline_rounded,
          'Privacy',
          'Last seen, photo, read receipts',
          () => Get.to(() => const PrivacyScreen()),
        ),
        _tile(
          Icons.notifications_none_rounded,
          'Notifications',
          'Message and call alerts',
          () => Get.to(() => const NotificationsScreen()),
        ),
        _tile(
          Icons.palette_outlined,
          'Appearance',
          'Theme and chat wallpaper',
          () => Get.to(() => const AppearanceScreen()),
        ),
        _tile(
          Icons.star_border_rounded,
          'Starred messages',
          'Messages you saved',
          () => Get.to(() => const StarredScreen()),
        ),
        _tile(
          Icons.block_rounded,
          'Blocked contacts',
          'Manage blocked people',
          () => Get.to(() => const BlockedScreen()),
        ),
        _tile(
          Icons.storage_outlined,
          'Storage and data',
          'Chats, media and usage',
          () => Get.to(() => const StorageScreen()),
        ),
        _tile(
          Icons.info_outline_rounded,
          'About ChatFlow',
          'Version 2.0.0',
          () => Get.to(() => const AboutScreen()),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout_rounded, color: FlowColors.danger),
          title: const Text(
            'Log out',
            style: TextStyle(color: FlowColors.danger),
          ),
          onTap: () async {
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
          },
        ),
      ],
    );
  }

  Widget _tile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: FlowColors.mintSoft,
        child: Icon(icon, color: FlowColors.emeraldDeep, size: 21),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: FlowColors.muted,
      ),
      onTap: onTap,
    );
  }
}

Future<void> _updateMe(Map<String, dynamic> data) async {
  final session = Get.find<SessionController>();
  await FirebaseFirestore.instance
      .collection('users')
      .doc(session.myUid)
      .set(data, SetOptions(merge: true));
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final nameCtrl = TextEditingController(
    text: Get.find<SessionController>().myName,
  );
  late final aboutCtrl = TextEditingController(
    text: Get.find<SessionController>().me.value?.about ?? '',
  );
  bool busy = false;

  @override
  void dispose() {
    nameCtrl.dispose();
    aboutCtrl.dispose();
    super.dispose();
  }

  Future<void> _changePhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;
    setState(() => busy = true);
    try {
      final url = await CloudinaryService.upload(
        bytes: await picked.readAsBytes(),
        fileName: picked.name,
        type: 'image',
      );
      await _updateMe({'profileImage': url});
      flowSnack('Photo updated', 'Your profile photo has been changed.');
    } catch (e) {
      flowSnack('Upload failed', '$e', error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _save() async {
    if (nameCtrl.text.trim().isEmpty) {
      flowSnack('Name needed', 'Your name cannot be empty.', error: true);
      return;
    }
    setState(() => busy = true);
    await _updateMe({
      'name': nameCtrl.text.trim(),
      'about': aboutCtrl.text.trim(),
    });
    if (mounted) setState(() => busy = false);
    flowSnack('Profile saved', 'Your profile has been updated.');
  }

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Center(
            child: Stack(
              children: [
                Obx(
                  () => FlowAvatar(
                    name: session.myName,
                    photo: session.myPhoto,
                    radius: 54,
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Material(
                    color: FlowColors.emerald,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: busy ? null : _changePhoto,
                      child: const Padding(
                        padding: EdgeInsets.all(9),
                        child: Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          TextField(
            controller: nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: aboutCtrl,
            decoration: const InputDecoration(
              labelText: 'About',
              prefixIcon: Icon(Icons.info_outline_rounded),
            ),
          ),
          const SizedBox(height: 14),
          Obx(
            () => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.mail_outline_rounded),
              title: const Text('Email'),
              subtitle: Text(session.me.value?.email ?? ''),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: busy ? null : _save,
            child: Text(busy ? 'Saving…' : 'Save profile'),
          ),
        ],
      ),
    );
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy')),
      body: Obx(() {
        final me = session.me.value;
        Widget toggle(String key, String title, String subtitle) {
          final value = me?.privacyFlag(key) ?? true;
          return SwitchListTile(
            value: value,
            activeThumbColor: FlowColors.emerald,
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(subtitle),
            onChanged: (v) => _updateMe({'privacy.$key': v}),
          );
        }

        return ListView(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 6),
              child: Text(
                'Choose what other people can see. Changes apply instantly.',
                style: TextStyle(color: FlowColors.muted),
              ),
            ),
            toggle(
              'lastSeen',
              'Last seen & online',
              'Show when you are online or were last active',
            ),
            toggle(
              'photo',
              'Profile photo',
              'Let contacts see your profile photo',
            ),
            toggle('about', 'About', 'Let contacts see your about text'),
            toggle(
              'readReceipts',
              'Read receipts',
              'Blue ticks when you read messages (off also hides theirs from you)',
            ),
            const Divider(height: 36),
            ListTile(
              leading: const Icon(Icons.block_rounded),
              title: const Text('Blocked contacts'),
              subtitle: Obx(() => Text('${session.blocked.length} blocked')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Get.to(() => const BlockedScreen()),
            ),
          ],
        );
      }),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Scaffold(
      appBar: AppBar(title: Text('Notifications')),
      body: Obx(() {
        final enabled = session.me.value?.notifications ?? true;
        return ListView(
          children: [
            SwitchListTile(
              value: enabled,
              activeThumbColor: FlowColors.emerald,
              title: const Text(
                'Message notifications',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Alerts for new messages while ChatFlow is open. Push notifications for closed app are coming in a later phase.',
              ),
              onChanged: (v) => _updateMe({'notifications': v}),
            ),
            const ListTile(
              leading: Icon(Icons.volume_up_outlined),
              title: Text('Notification tone'),
              subtitle: Text('Default'),
            ),
            const ListTile(
              leading: Icon(Icons.vibration_rounded),
              title: Text('Vibrate'),
              subtitle: Text('Default'),
            ),
          ],
        );
      }),
    );
  }
}

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          const Text(
            'Theme',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Obx(
            () => SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_rounded),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_rounded),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_rounded),
                  label: Text('Dark'),
                ),
              ],
              selected: {session.themeMode.value},
              onSelectionChanged: (s) => session.setThemeMode(s.first),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            'Colour theme',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pick ChatFlow\'s main colour. Applies everywhere, light and dark.',
            style: TextStyle(color: FlowColors.muted),
          ),
          const SizedBox(height: 16),
          Obx(
            () => Wrap(
              spacing: 14,
              runSpacing: 16,
              children: [
                for (final t in FlowThemes.all)
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => session.setColorTheme(t),
                    child: SizedBox(
                      width: 76,
                      child: Column(
                        children: [
                          Container(
                            width: 68,
                            height: 94,
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: t.lightBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: session.colorThemeId.value == t.id
                                    ? t.primary
                                    : Colors.grey.withValues(alpha: 0.4),
                                width: session.colorThemeId.value == t.id
                                    ? 2.6
                                    : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  height: 16,
                                  decoration: BoxDecoration(
                                    gradient: t.gradient,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    width: 34,
                                    height: 13,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(color: t.outlineLight),
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Container(
                                    width: 38,
                                    height: 13,
                                    decoration: BoxDecoration(
                                      gradient: t.sentGradient,
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: t.nav,
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: session.colorThemeId.value == t.id
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 12,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            t.name,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: session.colorThemeId.value == t.id
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            'Default chat wallpaper',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Applies to chats without their own wallpaper.',
            style: TextStyle(color: FlowColors.muted),
          ),
          const SizedBox(height: 16),
          Obx(() {
            final dark = Theme.of(context).brightness == Brightness.dark;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (var i = 0; i < Wallpapers.names.length; i++)
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => session.setDefaultWallpaper(i),
                    child: Column(
                      children: [
                        Container(
                          width: 68,
                          height: 94,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: Wallpapers.colors(i, dark),
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: session.defaultWallpaper.value == i
                                  ? FlowColors.emerald
                                  : Colors.grey.withValues(alpha: 0.4),
                              width: session.defaultWallpaper.value == i
                                  ? 2.6
                                  : 1,
                            ),
                          ),
                          child: session.defaultWallpaper.value == i
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: FlowColors.emerald,
                                )
                              : null,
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
            );
          }),
        ],
      ),
    );
  }
}

class BlockedScreen extends StatelessWidget {
  const BlockedScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Blocked contacts')),
      body: Obx(() {
        final blocked = session.blocked.toList();
        if (blocked.isEmpty) {
          return const EmptyState(
            icon: Icons.block_rounded,
            title: 'No blocked contacts',
            subtitle: 'People you block will appear here.',
          );
        }
        return ListView.builder(
          itemCount: blocked.length,
          itemBuilder: (_, i) {
            final u = session.userOf(blocked[i]);
            return ListTile(
              leading: FlowAvatar(name: u.displayName, photo: u.photo),
              title: Text(
                u.displayName,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                u.about,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: TextButton(
                onPressed: () async {
                  await ChatService.unblock(u.uid);
                  flowSnack(
                    'Unblocked',
                    '${u.displayName} can message you again.',
                  );
                },
                child: const Text('Unblock'),
              ),
            );
          },
        );
      }),
    );
  }
}

class StorageScreen extends StatelessWidget {
  const StorageScreen({super.key});

  Future<Map<String, int>> _counts() async {
    final chats = await ChatService.chatsStream().first;
    var messages = 0, media = 0, voice = 0;
    for (final chat in chats.take(40)) {
      final snap = await ChatService.messages(chat.chatId).get();
      messages += snap.docs.length;
      for (final d in snap.docs) {
        final type = d.data()['type'];
        if (type == 'image' || type == 'video' || type == 'document') media++;
        if (type == 'voice') voice++;
      }
    }
    return {
      'chats': chats.length,
      'messages': messages,
      'media': media,
      'voice': voice,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Storage and data')),
      body: FutureBuilder<Map<String, int>>(
        future: _counts(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          final c = snap.data ?? const {};
          Widget row(IconData icon, String label, int value) => ListTile(
            leading: CircleAvatar(
              backgroundColor: FlowColors.mintSoft,
              child: Icon(icon, color: FlowColors.emeraldDeep, size: 21),
            ),
            title: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            trailing: Text(
              '$value',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          );
          return ListView(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  'Your chats and media live securely in the cloud, so they use almost no space on this device.',
                  style: TextStyle(color: FlowColors.muted),
                ),
              ),
              row(Icons.forum_outlined, 'Chats', c['chats'] ?? 0),
              row(
                Icons.chat_bubble_outline_rounded,
                'Messages',
                c['messages'] ?? 0,
              ),
              row(
                Icons.photo_library_outlined,
                'Media & documents',
                c['media'] ?? 0,
              ),
              row(Icons.mic_none_rounded, 'Voice notes', c['voice'] ?? 0),
            ],
          );
        },
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                gradient: FlowColors.flowGradient,
                borderRadius: BorderRadius.circular(28),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.cover,
                  cacheWidth: 192,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Center(
            child: Text(
              'ChatFlow',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
          ),
          const Center(
            child: Text(
              'Version 2.0.0',
              style: TextStyle(color: FlowColors.muted),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'ChatFlow is a fast, pretty messenger with real-time chats, groups, '
            'status updates and LiveKit-powered audio & video calls.\n\n'
            'Built with Flutter, Firebase and LiveKit by Fahad Riaz.',
            style: TextStyle(height: 1.55),
          ),
        ],
      ),
    );
  }
}
