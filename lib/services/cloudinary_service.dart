import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;

import '../core/config.dart';

class UploadException implements Exception {
  final String message;
  UploadException(this.message);
  @override
  String toString() => message;
}

/// Media uploads. Cloudinary (unsigned) when configured via --dart-define,
/// otherwise Firebase Storage (chatflow/uid/...) so media works out of
/// the box on the live web build. No API secret ever ships in the app.
class CloudinaryService {
  static Future<String> upload({
    required Uint8List bytes,
    required String fileName,
    required String type, // image | video | voice | document
  }) async {
    if (AppConfig.cloudinaryReady) {
      try {
        return await _cloudinary(bytes, fileName, type);
      } catch (_) {
        // Fall through to Firebase Storage.
      }
    }
    return _firebase(bytes, fileName, type);
  }

  static Future<String> _firebase(
    Uint8List bytes,
    String fileName,
    String type,
  ) async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anon';
    final safe = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final ref = FirebaseStorage.instance.ref(
      'chatflow/$uid/${DateTime.now().millisecondsSinceEpoch}_$safe',
    );
    try {
      await ref.putData(
        bytes,
        SettableMetadata(contentType: _mime(safe, type)),
      );
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw UploadException(
        'Media upload failed (${e.code}). Firebase Storage rules may need publishing.',
      );
    }
  }

  static String _mime(String name, String type) {
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    return switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'gif' => 'image/gif',
      'webp' => 'image/webp',
      'mp4' => 'video/mp4',
      'mov' => 'video/quicktime',
      'webm' => 'video/webm',
      'm4a' => 'audio/mp4',
      'mp3' => 'audio/mpeg',
      'ogg' => 'audio/ogg',
      'wav' => 'audio/wav',
      'pdf' => 'application/pdf',
      _ => switch (type) {
        'image' => 'image/jpeg',
        'video' => 'video/mp4',
        'voice' => 'audio/mp4',
        _ => 'application/octet-stream',
      },
    };
  }

  static Future<String> _cloudinary(
    Uint8List bytes,
    String fileName,
    String type,
  ) async {
    final resource = switch (type) {
      'image' => 'image',
      'video' || 'voice' => 'video',
      _ => 'raw',
    };
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/${AppConfig.cloudinaryCloudName}/$resource/upload',
    );
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
      ..fields['folder'] = 'chatflow'
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: fileName),
      );
    final streamed = await request.send().timeout(const Duration(seconds: 90));
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw UploadException(
        'Cloudinary upload failed (${streamed.statusCode}).',
      );
    }
    final json = jsonDecode(body) as Map<String, dynamic>;
    final url = json['secure_url'] as String?;
    if (url == null || url.isEmpty) {
      throw UploadException('Upload failed: no URL returned.');
    }
    return url;
  }
}
