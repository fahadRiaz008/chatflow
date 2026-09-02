import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

class ChatMessage extends StatelessWidget {
  const ChatMessage({super.key, required this.data, required this.isMe});

  final Map<String, dynamic> data;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final String type = data['type'] ?? 'text';
    final String text = data['text'] ?? '';
    final String fileUrl = data['fileUrl'] ?? '';
    final String fileName = data['fileName'] ?? '';

    final dynamic rawTime = data['time'];

    String formattedTime = '';

    if (rawTime != null) {
      DateTime dt;

      if (rawTime is Timestamp) {
        dt = rawTime.toDate();
      } else if (rawTime is DateTime) {
        dt = rawTime;
      } else {
        dt = DateTime.now();
      }

      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final minute = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour >= 12 ? 'PM' : 'AM';

      formattedTime = '$hour:$minute $period';
    }

    if (type == 'image') {
      return _imageMessage(context, fileUrl, text, formattedTime);
    }

    if (type == 'video') {
      return Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: VideoMessageBubble(
          fileUrl: fileUrl,
          fileName: fileName,
          caption: text,
          time: formattedTime,
          isMe: isMe,
        ),
      );
    }

    if (type == 'document') {
      return _documentMessage(fileUrl, fileName, text, formattedTime);
    }

    return _textMessage(text, formattedTime);
  }

  Widget _imageMessage(
    BuildContext context,
    String fileUrl,
    String caption,
    String time,
  ) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: isMe ? AppColors.secondary : AppColors.primary,
          borderRadius: BorderRadius.circular(19),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: 80,
                  maxHeight: 360,
                ),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.05),
                  border: Border.all(color: Colors.white.withOpacity(0.18)),
                ),
                child: Image.network(
                  fileUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    }

                    return SizedBox(
                      height: 160,
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white.withOpacity(0.9),
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return SizedBox(
                      height: 140,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image_outlined,
                              color: Colors.white.withOpacity(0.8),
                              size: 38,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Unable to load image',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (caption.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(7, 8, 7, 4),
                child: Text(
                  caption,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(7, 3, 5, 3),
              child: _timeRow(time),
            ),
          ],
        ),
      ),
    );
  }

  Widget _documentMessage(
    String fileUrl,
    String fileName,
    String caption,
    String time,
  ) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        width: 285,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isMe ? AppColors.secondary : AppColors.primary,
          borderRadius: BorderRadius.circular(19),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.insert_drive_file_rounded,
                    color: Colors.white,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    fileName.isEmpty ? 'Document' : fileName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Material(
                  color: Colors.white.withOpacity(0.12),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: fileUrl.isEmpty
                        ? null
                        : () => launchUrl(
                            Uri.parse(fileUrl),
                            mode: LaunchMode.externalApplication,
                          ),
                    child: const Padding(
                      padding: EdgeInsets.all(9),
                      child: Icon(
                        Icons.download_rounded,
                        color: Colors.white,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (caption.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    caption,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ),
            Align(alignment: Alignment.centerRight, child: _timeRow(time)),
          ],
        ),
      ),
    );
  }

  Widget _textMessage(String text, String time) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 310),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(13, 9, 10, 7),
        decoration: BoxDecoration(
          color: isMe ? AppColors.secondary : AppColors.primary,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 5),
            bottomRight: Radius.circular(isMe ? 5 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.045),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _timeRow(time),
          ],
        ),
      ),
    );
  }

  Widget _timeRow(String time) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (time.isNotEmpty)
          Text(
            time,
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 9.5,
            ),
          ),
        if (isMe) ...[
          const SizedBox(width: 3),
          const Icon(
            Icons.done_all_rounded,
            size: 13,
            color: Color(0xFF9DDCFF),
          ),
        ],
      ],
    );
  }
}

class VideoMessageBubble extends StatefulWidget {
  const VideoMessageBubble({
    super.key,
    required this.fileUrl,
    required this.fileName,
    required this.caption,
    required this.time,
    required this.isMe,
  });

  final String fileUrl;
  final String fileName;
  final String caption;
  final String time;
  final bool isMe;

  @override
  State<VideoMessageBubble> createState() => _VideoMessageBubbleState();
}

class _VideoMessageBubbleState extends State<VideoMessageBubble> {
  late final VideoPlayerController _controller;
  late final Future<void> _initializeVideo;

  @override
  void initState() {
    super.initState();

    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.fileUrl));

    _initializeVideo = _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.78,
      ),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: widget.isMe ? AppColors.secondary : AppColors.primary,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: FutureBuilder<void>(
        future: _initializeVideo,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SizedBox(
              height: 180,
              child: Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
            );
          }

          if (snapshot.hasError || !_controller.value.isInitialized) {
            return Column(
              children: [
                const SizedBox(
                  height: 100,
                  child: Center(
                    child: Icon(
                      Icons.video_file_outlined,
                      color: Colors.white,
                      size: 45,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: widget.fileUrl.isEmpty
                      ? null
                      : () => launchUrl(
                          Uri.parse(widget.fileUrl),
                          mode: LaunchMode.externalApplication,
                        ),
                  icon: const Icon(
                    Icons.open_in_new_rounded,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Open video',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          }

          final ratio = _controller.value.aspectRatio;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white.withOpacity(0.18)),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_controller.value.isPlaying) {
                          _controller.pause();
                        } else {
                          _controller.play();
                        }
                      });
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 360),
                      child: AspectRatio(
                        aspectRatio: ratio > 0 ? ratio : 16 / 9,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            VideoPlayer(_controller),
                            AnimatedOpacity(
                              duration: const Duration(milliseconds: 180),
                              opacity: _controller.value.isPlaying ? 0 : 1,
                              child: Container(
                                color: Colors.black.withOpacity(0.18),
                                child: const Center(
                                  child: Icon(
                                    Icons.play_circle_fill_rounded,
                                    color: Colors.white,
                                    size: 62,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.fileName.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 8, 6, 2),
                  child: Text(
                    widget.fileName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (widget.caption.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 5, 6, 2),
                  child: Text(
                    widget.caption,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 4, 4, 2),
                child: _videoTimeRow(widget.time, widget.isMe),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _videoTimeRow(String time, bool isMe) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (time.isNotEmpty)
            Text(
              time,
              style: TextStyle(
                color: Colors.white.withOpacity(0.65),
                fontSize: 9.5,
              ),
            ),
          if (isMe) ...[
            const SizedBox(width: 3),
            const Icon(
              Icons.done_all_rounded,
              size: 13,
              color: Color(0xFF9DDCFF),
            ),
          ],
        ],
      ),
    );
  }
}
