import 'package:chatflow/utils/Cloudinary_Services/CloudinaryServices.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileCtrl extends GetxController {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  // final TextEditingController passwordCtrl = TextEditingController();
  final TextEditingController numbrCtrl = TextEditingController();

  final firestore = FirebaseFirestore.instance;

  RxBool isLoading = false.obs;
  RxString profileImage = "".obs;
  String? imagePath;
   String? imageUrl ;

  final String uid;

  EditProfileCtrl({required this.uid});

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      isLoading.value = true;

      final doc = await firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        final data = doc.data()!;

        nameCtrl.text = data['name'] ?? '';
        emailCtrl.text = data['email'] ?? '';
        // passwordCtrl.text = data['password'] ?? '';
        numbrCtrl.text = data['phone number'] ?? '';
        profileImage.value = data['profileImage'] ?? '';
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Profile load nahi ho saki',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  } 

  Future<void> changeProfileImage() async {
  try {
    final ImagePicker picker = ImagePicker();

    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile == null) {
      return;
    }

    imagePath = pickedFile.path;

    final bytes = await pickedFile.readAsBytes();

    isLoading.value = true;

    imageUrl = await Cloudinaryservices().uploadFile(
      fileBytes: bytes,
      fileName: pickedFile.name,
      fileType: 'image',
    );

    if (imageUrl == null || imageUrl!.isEmpty) {
      Get.snackbar(
        'Error',
        'Image upload nahi ho saki',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    await firestore.collection('users').doc(uid).update({
      'profileImage': imageUrl,
    });

    profileImage.value = imageUrl!;

    Get.snackbar(
      'Success',
      'Profile picture updated',
      snackPosition: SnackPosition.BOTTOM,
    );
  } catch (e) {
    print("PROFILE IMAGE ERROR: $e");

    Get.snackbar(
      'Error',
      'Profile picture update nahi ho saki',
      snackPosition: SnackPosition.BOTTOM,
    );
  } finally {
    isLoading.value = false;
  }
}

  Future<void> updateProfile() async {
    
    if (nameCtrl.text.trim().isEmpty ||
        emailCtrl.text.trim().isEmpty ||
        numbrCtrl.text.trim().isEmpty) {
      Get.snackbar(
        'Required',
        'Please tamam fields fill karein',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      
      isLoading.value = true;

      await firestore.collection('users').doc(uid).update({
        'name': nameCtrl.text.trim(),
        'email': emailCtrl.text.trim(),
        'phone number': numbrCtrl.text.trim(),
        'profileImage': imageUrl

      });
      Get.back();
      Get.snackbar(
        'Success',
        'Profile successfully updated',
        snackPosition: SnackPosition.BOTTOM,
      );

    
    } catch (e) {
      print("UPDATE ERROR: $e");
      Get.snackbar(
        'Error',
        'Profile update nahi ho saki',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    
    numbrCtrl.dispose();

    super.onClose();
  }
}
