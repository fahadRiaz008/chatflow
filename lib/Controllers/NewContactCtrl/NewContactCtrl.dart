import 'package:chatflow/views/ContactScreen/ContactScreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Newcontactctrl extends GetxController{

final TextEditingController firstnameCtrl = TextEditingController();
final TextEditingController lastnameCtrl = TextEditingController();
final TextEditingController numberCtrl = TextEditingController();
final TextEditingController emailCtrl = TextEditingController();

final firestore =FirebaseFirestore.instance;
RxBool isloading = false.obs;

  Future<void> newContact() async {
  isloading.value = true;
  await firestore.collection('users').doc().set({
  
    'name': '${firstnameCtrl.text.trim()} ${lastnameCtrl.text.trim()}',
     'phone Number': numberCtrl.text.trim(),
     'email': emailCtrl.text.trim(),

  });
Get.snackbar(
      "Contact Added Successfully",
      "You can now Chat with this Contact",
      snackPosition: SnackPosition.BOTTOM,
    );
    isloading.value = false;
    Get.off(() => ContactScreen());
  }

  // ignore: non_constant_identifier_names
  Future<void> NewContact() => newContact();
}