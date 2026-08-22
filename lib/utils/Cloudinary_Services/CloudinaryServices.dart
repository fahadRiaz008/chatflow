
import 'package:cloudinary/cloudinary.dart';

class Cloudinaryservices {
final cloudinary = Cloudinary.signedConfig(
    apiKey: "995243676985756",
    apiSecret: "NGdVSgA5ZMxGfLs6aYsw65SX744",
    cloudName: "jfjrlmke",
  );
  uploadImage(String filePath)async{

    try {
        final response = await cloudinary.upload(
          file: filePath,
          resourceType: CloudinaryResourceType.image,
        );
        return response.secureUrl;
    }catch (e){
      print('Error uploading image: $e');
      return null;
    }
  }
}