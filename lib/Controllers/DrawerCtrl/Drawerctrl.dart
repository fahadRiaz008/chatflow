import 'package:chatflow/views/LoginScreen/LoginScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';

class Drawerctrl extends GetxController {
  FirebaseAuth auth = FirebaseAuth.instance;
  final box = GetStorage();

  logout() async {
    try {
      await auth.signOut().then((v) {
        Get.offAll(Loginscreen());
        box.erase();
      });
    } catch (e) {
      Get.snackbar('Error', '$e');
    }
  }
}