import 'package:chatflow/views/Dashboard/Dashboard.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class Loginctrl extends GetxController {
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();

  RxBool isPasswordVisible = false.obs;
 RxBool isloading = false.obs;
  final box = GetStorage();
  
  void togglePassword() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> loginButton(String email, String pass) async {
    final auth = FirebaseAuth.instance;

    isloading.value = true;

    try {
      await auth.signInWithEmailAndPassword(email: email, password: pass);

      final user = auth.currentUser;

      if (user != null) {
        await box.write('isLoggedIn', true);
        await box.write('uid', user.uid);

        print("LOGIN UID: ${box.read('uid')}");

        Get.snackbar("Login Successful", "Welcome back!");

        Get.off(() => Dashboard());
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        Get.snackbar("Login Failed", "No user found for that email.");
      } else if (e.code == 'wrong-password') {
        Get.snackbar("Login Failed", "Wrong password provided for that user.");
      } else {
        Get.snackbar("Login Failed", "An error occurred. Please try again.");
      }
    } catch (e) {
      Get.snackbar("Login Failed", e.toString());
    } finally {
      isloading.value = false;
    }
  }
}