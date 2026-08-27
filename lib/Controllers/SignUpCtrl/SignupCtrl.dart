import 'dart:typed_data';
import 'package:chatflow/utils/Cloudinary_Services/CloudinaryServices.dart';
import 'package:chatflow/views/LoginScreen/LoginScreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class Signupctrl extends GetxController {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController numberCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();
  final TextEditingController confirmpassCtrl = TextEditingController();

  RxBool isPasswordVisible = false.obs;
  RxBool isConfirmPasswordVisible = false.obs;
  RxBool isLoading = false.obs;
  RxString imagePath = ''.obs;
  RxString imageName = ''.obs;
  Rx<Uint8List?> imageBytes = Rx<Uint8List?>(null);
  RxString profileImage = ''.obs;

  final firestore = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  void togglePassword() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPassword() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  Future<void> pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();

      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile == null) {
        return;
      }

      imagePath.value = pickedFile.path;
      imageName.value = pickedFile.name;
      imageBytes.value = await pickedFile.readAsBytes();

      print("Selected Image: ${imagePath.value}");
    } catch (e) {
      print("Image Picker Error: $e");
    }
  }

  Future<void> signupButton() async {
    if (nameCtrl.text.trim().isEmpty ||
        emailCtrl.text.trim().isEmpty ||
        numberCtrl.text.trim().isEmpty ||
        passwordCtrl.text.trim().isEmpty ||
        confirmpassCtrl.text.trim().isEmpty) {
      Get.snackbar(
        "Required",
        "Please fill all fields",
        snackPosition: SnackPosition.BOTTOM,
      );

      return;
    }

    if (passwordCtrl.text != confirmpassCtrl.text) {
      Get.snackbar(
        "Password Error",
        "Passwords do not match",
        snackPosition: SnackPosition.BOTTOM,
      );

      return;
    }

    try {
      isLoading.value = true;

      await auth.createUserWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      );

      final String uid = auth.currentUser!.uid;

      print("Firebase Account Created");
      print("UID: $uid");

      if (imageBytes.value != null || imagePath.value.isNotEmpty) {
        final String? uploadedUrl = await Cloudinaryservices().uploadImage(
          filePath: imagePath.value,
          fileBytes: imageBytes.value,
          fileName: imageName.value,
        );

        if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
          profileImage.value = uploadedUrl;

          print("Cloudinary URL:");
          print(profileImage.value);
        }
      }

      await firestore.collection('users').doc(uid).set({
        'name': nameCtrl.text.trim(),

        'email': emailCtrl.text.trim(),

        'phone number': numberCtrl.text.trim(),

        'profileImage': profileImage.value,
        'time': Timestamp.now(),
      });

      print("User Added To Firestore");

      isLoading.value = false;

      Get.snackbar(
        "Account Created",
        "You can now login",
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.off(() => Loginscreen());
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;

      Get.snackbar(
        "Signup Error",
        e.message ?? "Authentication error",
        snackPosition: SnackPosition.BOTTOM,
      );
    } on FirebaseException catch (e) {
      isLoading.value = false;

      Get.snackbar(
        "Firestore Error",
        e.message ?? "Could not save user data",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      isLoading.value = false;

      print("Signup Error: $e");

      Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    numberCtrl.dispose();
    passwordCtrl.dispose();
    confirmpassCtrl.dispose();

    super.onClose();
  }
}
