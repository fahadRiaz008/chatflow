import 'package:chatflow/views/LoginScreen/LoginScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class Homectrl extends GetxController {
  FirebaseAuth auth = FirebaseAuth.instance;
  final box =GetStorage();

}
