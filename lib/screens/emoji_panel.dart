import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';

/// Emoji picker, loaded on demand (deferred) from the chat screen.
class EmojiPanel extends StatelessWidget {
  final void Function(String emoji) onEmoji;
  const EmojiPanel({super.key, required this.onEmoji});

  @override
  Widget build(BuildContext context) {
    return EmojiPicker(
      onEmojiSelected: (_, emoji) => onEmoji(emoji.emoji),
      config: const Config(),
    );
  }
}
