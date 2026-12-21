import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../core/theme.dart';

/// Full-screen video player, loaded on demand (deferred).
class VideoViewer extends StatefulWidget {
  final String url;
  const VideoViewer({required this.url});
  @override
  State<VideoViewer> createState() => VideoViewerState();
}

class VideoViewerState extends State<VideoViewer> {
  late final VideoPlayerController _ctrl = VideoPlayerController.networkUrl(
    Uri.parse(widget.url),
  );
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _ctrl.initialize().then((_) {
      if (mounted) {
        setState(() => _ready = true);
        _ctrl.play();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: _ready
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AspectRatio(
                    aspectRatio: _ctrl.value.aspectRatio,
                    child: VideoPlayer(_ctrl),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(
                          _ctrl.value.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 34,
                        ),
                        onPressed: () => setState(
                          () => _ctrl.value.isPlaying
                              ? _ctrl.pause()
                              : _ctrl.play(),
                        ),
                      ),
                      SizedBox(
                        width: 220,
                        child: VideoProgressIndicator(
                          _ctrl,
                          allowScrubbing: true,
                          colors: VideoProgressColors(
                            playedColor: FlowColors.emerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : const CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}
