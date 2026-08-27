import 'package:chatflow/utils/Cloudinary_Services/CloudinaryServices.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:get/state_manager.dart';
import 'package:image_picker/image_picker.dart';

class Chatscreenctrl extends GetxController {
  final String otherUid;
  final TextEditingController messageCtrl = TextEditingController();

  Chatscreenctrl(this.otherUid);

  String get myUid => FirebaseAuth.instance.currentUser!.uid;
  String get chatId {
    final ids = [myUid, otherUid]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  CollectionReference<Map<String, dynamic>> get messages => FirebaseFirestore
      .instance
      .collection('chats')
      .doc(chatId)
      .collection('messages');

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;
    messages.add({
      'text': text.trim(),
      'sender id': myUid,
      'receiver id': otherUid,
      'time': DateTime.now(),
      'type': 'text', 
    });
  }

  final ImagePicker picker = ImagePicker();

  Future<void> pickAndSendImage() async {
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      final bytes = await image.readAsBytes();

      final String? url = await Cloudinaryservices().uploadImage(
        fileBytes: bytes,
        filePath: image.path,
        fileName: image.name,
      );

      if (url != null && url.isNotEmpty) {
        await messages.add({
          'imageUrl': url,
          'sender id': myUid,
          'receiver id': otherUid,
          'time': FieldValue.serverTimestamp(),
          'type': 'image',
        });
      }
    } catch (e) {
      print('Error picking/sending image: $e');
    }
  }
}
