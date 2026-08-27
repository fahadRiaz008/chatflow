import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class   Profilectrl extends GetxController {
 
   final ImagePicker imagepicker = ImagePicker();

     void uploadimage(){
      imagepicker.pickImage(source: ImageSource.gallery);
     }

}
