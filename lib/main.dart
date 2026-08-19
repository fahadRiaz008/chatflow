import 'package:chatflow/firebase_options.dart';
import 'package:chatflow/views/ChatScreen/ChatScreen.dart';
import 'package:chatflow/views/Dashboard/Dashboard.dart';
import 'package:chatflow/views/SplashScreen/SplashScreen.dart';
import 'package:cloudinary_flutter/cloudinary_object.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_storage/get_storage.dart';

late CloudinaryObject cloudinary;

void main() async {
  cloudinary = CloudinaryObject.fromCloudName(cloudName: 'ml_default');
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GetStorage.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ChatFlow',

      home: Splashscreen(),
    );
  }
}
