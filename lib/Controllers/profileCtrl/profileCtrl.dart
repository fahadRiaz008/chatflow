import 'package:chatflow/views/LoginScreen/LoginScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';

class   Profilectrl extends GetxController {
 
   final ImagePicker imagepicker = ImagePicker();

     uploadimage(){
      imagepicker.pickImage(source: ImageSource.gallery);
     }

}
