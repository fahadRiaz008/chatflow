import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../core/theme.dart';
import '../models/models.dart';
import '../screens/calls_screens.dart' deferred as calls;
import '../services/chat_service.dart';

class SessionController extends GetxController with WidgetsBindingObserver {
  final box = GetStorage();
  final Rxn<User> authUser = Rxn<User>();
  final Rxn<AppUser> me = Rxn<AppUser>();
  final RxMap<String, AppUser> users = <String, AppUser>{}.obs;
  final RxSet<String> blocked = <String>{}.obs;
  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  final RxString colorThemeId = FlowThemes.deepOcean.id.obs;
  final RxInt defaultWallpaper = 0.obs;

  /// Selected chat for the web two-pane layout.
  final Rxn<ChatTarget> selectedChat = Rxn<ChatTarget>();

  StreamSubscription? _meSub;
  StreamSubscription? _usersSub;
  StreamSubscription? _blockedSub;
  StreamSubscription? _callsSub;
  StreamSubscription? _chatsSub;
  String? _incomingShownFor;
  final Set<String> _deliveredMarked = {};

  String get myUid => authUser.value?.uid ?? '';
  bool get isLoggedIn => authUser.value != null;
  String get myName => me.value?.displayName ?? 'ChatFlow user';
  String get myPhoto => me.value?.photo ?? '';

  AppUser userOf(String uid) =>
      users[uid] ?? AppUser(uid: uid, name: 'ChatFlow user');

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    themeMode.value = switch (box.read<String>('themeMode')) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    colorThemeId.value = FlowThemes.byId(box.read<String>('colorTheme')).id;
    FlowThemes.current = FlowThemes.byId(colorThemeId.value);
    defaultWallpaper.value = box.read<int>('wallpaper_default') ?? 0;
    FirebaseAuth.instance.authStateChanges().listen(_onAuth);
  }

  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    box.write('themeMode', mode.name);
  }

  void setColorTheme(FlowPalette palette) {
    FlowThemes.current = palette;
    colorThemeId.value = palette.id;
    box.write('colorTheme', palette.id);
  }

  int wallpaperFor(String chatId) =>
      box.read<int>('wallpaper_$chatId') ?? defaultWallpaper.value;
  void setWallpaper(String chatId, int index) =>
      box.write('wallpaper_$chatId', index);
  String? customWallpaperFor(String chatId) =>
      box.read<String>('wallpaper_custom_$chatId');
  void setCustomWallpaper(String chatId, String base64Image) {
    box.write('wallpaper_custom_$chatId', base64Image);
    box.write('wallpaper_$chatId', -1);
  }

  void setDefaultWallpaper(int index) {
    defaultWallpaper.value = index;
    box.write('wallpaper_default', index);
  }

  Future<void> _onAuth(User? user) async {
    authUser.value = user;
    await _meSub?.cancel();
    await _usersSub?.cancel();
    await _blockedSub?.cancel();
    await _callsSub?.cancel();
    await _chatsSub?.cancel();
    if (user == null) {
      me.value = null;
      users.clear();
      blocked.clear();
      selectedChat.value = null;
      return;
    }
    _meSub = ChatService.userStream(user.uid).listen((u) => me.value = u);
    _usersSub = ChatService.usersStream().listen(users.assignAll);
    _blockedSub = ChatService.blockedStream().listen(blocked.assignAll);
    _listenIncomingCalls(user.uid);
    _listenDelivered(user.uid);
    await setPresence(true);
  }

  void _listenDelivered(String uid) {
    _chatsSub = ChatService.chatsStream().listen((chats) {
      for (final chat in chats) {
        final key = '${chat.chatId}:${chat.data['lastMessageId']}';
        if (chat.lastSenderId != uid && !_deliveredMarked.contains(key)) {
          _deliveredMarked.add(key);
          ChatService.markDelivered(chat);
        }
      }
    }, onError: (_) {});
  }

  void _listenIncomingCalls(String uid) {
    _callsSub = FirebaseFirestore.instance
        .collection('calls')
        .where('participants', arrayContains: uid)
        .where('status', isEqualTo: 'ringing')
        .snapshots()
        .listen((snap) {
          for (final doc in snap.docs) {
            final call = CallRecord(doc.id, doc.data());
            if (call.callerId == uid) continue;
            if (blocked.contains(call.callerId)) continue;
            final created = call.createdAt;
            if (created != null &&
                DateTime.now().difference(created).inSeconds > 60) {
              continue;
            }
            if (_incomingShownFor == call.id) continue;
            _incomingShownFor = call.id;
            calls.loadLibrary().then((_) {
              Get.to(() => calls.IncomingCallScreen(callId: call.id))?.then((
                _,
              ) {
                if (_incomingShownFor == call.id) _incomingShownFor = null;
              });
            });
            break;
          }
        }, onError: (_) {});
  }

  Future<void> setPresence(bool online) async {
    final uid = myUid;
    if (uid.isEmpty) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'isOnline': online,
        'lastSeen': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!isLoggedIn) return;
    if (state == AppLifecycleState.resumed) {
      setPresence(true);
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      setPresence(false);
    }
  }

  Future<void> logout() async {
    await setPresence(false);
    await FirebaseAuth.instance.signOut();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _meSub?.cancel();
    _usersSub?.cancel();
    _blockedSub?.cancel();
    _callsSub?.cancel();
    _chatsSub?.cancel();
    super.onClose();
  }
}
