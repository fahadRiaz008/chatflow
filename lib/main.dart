import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'controllers/session_controller.dart';
import 'core/theme.dart';
import 'firebase_options.dart';
import 'screens/auth_screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Parallel init: first frame sooner on slow connections.
  await Future.wait([
    GetStorage.init(),
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
  ]);
  Get.put(SessionController(), permanent: true);
  runApp(const ChatFlowApp());
}

class ChatFlowApp extends StatelessWidget {
  const ChatFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    return Obx(
      () => GetMaterialApp(
        title: 'ChatFlow',
        debugShowCheckedModeBanner: false,
        theme: flowTheme(Brightness.light),
        darkTheme: flowTheme(Brightness.dark),
        themeMode: session.themeMode.value,
        // colorThemeId read so Obx rebuilds whole app on picker change
        key: ValueKey(session.colorThemeId.value),
        builder: (context, child) => AnimatedTheme(
          data: Theme.of(context),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
