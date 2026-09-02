
import 'dart:typed_data';
import 'package:cloudinary/cloudinary.dart';

class Cloudinaryservices {
  final cloudinary = Cloudinary.signedConfig(
    apiKey: "995243676985756",
    apiSecret: "NGdVSgA5ZMxGfLs6aYsw65SX744",
    cloudName: "jfjrlmke",
  );

    Future<String?> uploadFile({
    required Uint8List fileBytes,
    required String fileName,
    required String fileType,
  }) async {
    try {
      CloudinaryResourceType resourceType;

      if (fileType == 'image') {
        resourceType = CloudinaryResourceType.image;
      } 
      else if (fileType == 'video') {
        resourceType = CloudinaryResourceType.video;
      } 
      else {
        resourceType = CloudinaryResourceType.raw;
      }

      final response = await cloudinary.upload(
        fileBytes: fileBytes,
        fileName: fileName,
        resourceType: resourceType,
      );

      if (response.isSuccessful) {
        return response.secureUrl;
      } else {
        print("Upload Error: ${response.error}");
        return null;
      }
    } catch (e) {
      print("Upload Exception: $e");
      return null;
    }
  }
}
