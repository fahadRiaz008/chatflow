import 'calls_screens.dart' deferred as calls;

/// Loads the heavy call screens (LiveKit) only when a call actually
/// starts, keeping them out of the first-load bundle.
Future<void> startCallAndOpen({
  required List<String> participantUids,
  required String calleeName,
  required String calleePhoto,
  required bool video,
  bool isGroup = false,
  String groupName = '',
}) async {
  await calls.loadLibrary();
  await calls.startCallAndOpen(
    participantUids: participantUids,
    calleeName: calleeName,
    calleePhoto: calleePhoto,
    video: video,
    isGroup: isGroup,
    groupName: groupName,
  );
}
