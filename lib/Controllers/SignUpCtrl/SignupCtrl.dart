import 'package:chatflow/views/LoginScreen/LoginScreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class Signupctrl extends GetxController {
  void onInit() {
    super.onInit();
  }
final TextEditingController nameCtrl = TextEditingController();
final TextEditingController emailCtrl = TextEditingController();
final TextEditingController numberCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();
  final TextEditingController confirmpassCtrl = TextEditingController();

  RxBool isPasswordVisible = false.obs;
  RxBool isConfirmPasswordVisible = false.obs;
  RxBool isloading = false.obs;

  togglePassword() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }
  toggleConfirmPassword() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  Future <void> SignupButton ()async{
    try {
      isloading.value = true;

      final auth = FirebaseAuth.instance;
      final firestore = FirebaseFirestore.instance;

      await auth.createUserWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      );

      // Get user UID
      String uid = auth.currentUser?.uid ?? '';

      print("Firebase Auth Account Created");
      print("UID: $uid");

      // Add user data to Firestore
      await firestore.collection('users').doc(uid).set({
        'name': nameCtrl.text.trim(),
        'email': emailCtrl.text.trim(),
        'phone number': numberCtrl.text.trim(),
      });

      print("User Added To Firestore");

      Get.snackbar(
        "Account Created",
        "You can now login with your credentials",
        snackPosition: SnackPosition.BOTTOM,
      );

      isloading.value = false;

      // Back to Login Screen
      Get.off(() => Loginscreen());
    } on FirebaseAuthException catch (e) {
      isloading.value = false;

      print("Firebase Auth Error: ${e.code}");
      print("Message: ${e.message}");

      Get.snackbar(
        "Signup Error",
        e.message ?? "Authentication error",
        snackPosition: SnackPosition.BOTTOM,
      );
    } on FirebaseException catch (e) {
      isloading.value = false;

      print("Firestore Error: ${e.code}");
      print("Message: ${e.message}");

      Get.snackbar(
        "Firestore Error",
        e.message ?? "Could not save user data",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      isloading.value = false;

      print("Other Error: $e");

      Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }


}