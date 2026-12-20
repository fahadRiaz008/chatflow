import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../core/config.dart';

class UploadException implements Exception {
  final String message;
  UploadException(this.message);
  @override
  String toString() => message;
}

/// Unsigned Cloudinary uploads. No API secret ever ships in the app:
/// the cloud name + unsigned upload preset come from --dart-define.
class CloudinaryService {
  static Future<String> upload({
    required Uint8List bytes,
    required String fileName,
    required String type, // image | video | voice | document
  }) async {
    if (!AppConfig.cloudinaryReady) {
      throw UploadException(AppConfig.cloudinarySetupHint);
    }
    final resource = switch (type) {
      'image' => 'image',
      'video' || 'voice' => 'video',
      _ => 'raw',
    };
    final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/${AppConfig.cloudinaryCloudName}/$resource/upload');
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
      ..fields['folder'] = 'chatflow'
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));
    final streamed = await request.send().timeout(const Duration(seconds: 90));
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw UploadException(
          'Upload failed (${streamed.statusCode}). Check the Cloudinary unsigned preset.');
    }
    final json = jsonDecode(body) as Map<String, dynamic>;
    final url = json['secure_url'] as String?;
    if (url == null || url.isEmpty) {
      throw UploadException('Upload failed: no URL returned.');
    }
    return url;
  }
}
