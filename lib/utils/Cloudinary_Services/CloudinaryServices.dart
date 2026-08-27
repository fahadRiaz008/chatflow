
import 'dart:typed_data';
import 'package:cloudinary/cloudinary.dart';

class Cloudinaryservices {
  final cloudinary = Cloudinary.signedConfig(
    apiKey: "995243676985756",
    apiSecret: "NGdVSgA5ZMxGfLs6aYsw65SX744",
    cloudName: "jfjrlmke",
  );

  Future<String?> uploadImage({
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
  }) async {
    try {
      final response = await cloudinary.upload(
        file: filePath,
        fileBytes: fileBytes,
        fileName: fileName,
        resourceType: CloudinaryResourceType.image,
      );
      if (response.isSuccessful) {
        return response.secureUrl;
      } else {
        print('Error uploading image: ${response.error}');
        return null;
      }
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }
}