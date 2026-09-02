import 'dart:typed_data';

import 'package:chatflow/Controllers/ChatScreenCtrl/ChatScreenCtrl.dart';
import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:flutter/material.dart';

class AttachmentPreview extends StatelessWidget {
  final Chatscreenctrl ctrl;

  const AttachmentPreview({super.key, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final file = ctrl.selectedFile;

    if (file == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(left: 2, right: 2, bottom: 8),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider.withOpacity(0.7)),
      ),
      child: Stack(
        children: [
          if (ctrl.selectedFileType == 'image') _imagePreview(file),

          if (ctrl.selectedFileType == 'video') _videoPreview(file),

          if (ctrl.selectedFileType == 'document') _documentPreview(file),

          Positioned(
            top: 7,
            right: 7,
            child: GestureDetector(
              onTap: ctrl.removeAttachment,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.65),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.35)),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePreview(dynamic file) {
    return FutureBuilder<Uint8List?>(
      future: file
          .readAsBytes()
          .then<Uint8List?>((bytes) => bytes)
          .catchError((_) => null),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 220,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.04),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2.5,
              ),
            ),
          );
        }

        if (snapshot.data == null || snapshot.data!.isEmpty) {
          return Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.04),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Icon(
                Icons.broken_image_outlined,
                size: 40,
                color: AppColors.textMuted,
              ),
            ),
          );
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: Image.memory(
              snapshot.data!,
              width: double.infinity,
              fit: BoxFit.contain,
            ),
          ),
        );
      },
    );
  }

  Widget _videoPreview(dynamic file) {
    return Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.15),
                  Colors.black.withOpacity(0.55),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              color: Colors.black87,
              size: 36,
            ),
          ),
          Positioned(
            left: 14,
            bottom: 12,
            right: 45,
            child: Text(
              file.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _documentPreview(dynamic file) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.09),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.insert_drive_file_rounded,
              color: Colors.redAccent,
              size: 31,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Document",
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  file.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
