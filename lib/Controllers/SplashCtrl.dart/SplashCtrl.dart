import 'package:chatflow/views/Dashboard/Dashboard.dart';
import 'package:chatflow/views/LoginScreen/LoginScreen.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:get_storage/get_storage.dart';

class SplashCtrl extends GetxController {
  @override
  void onInit() {
    super.onInit();
     final box = GetStorage();
     bool isLoggedIn = box.read('isLoggedIn') ?? false;

    Future.delayed(Duration(seconds: 3), () {
      

      if (isLoggedIn) {
        Get.off(() => Dashboard());
      } else {
        Get.off(() => Loginscreen());
      }
    });
  }
}
