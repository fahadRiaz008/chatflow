/// Build-time configuration. Secrets are NEVER committed: pass values with
/// --dart-define when running/building, e.g.
/// flutter run --dart-define=CLOUDINARY_CLOUD_NAME=xxx
///             --dart-define=CLOUDINARY_UPLOAD_PRESET=chatflow_unsigned
///             --dart-define=LIVEKIT_TOKEN_SERVER_ID=xxxx
class AppConfig {
  static const cloudinaryCloudName =
      String.fromEnvironment('CLOUDINARY_CLOUD_NAME');
  static const cloudinaryUploadPreset =
      String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET');

  /// LiveKit Cloud development token server id (testing only).
  static const livekitTokenServerId =
      String.fromEnvironment('LIVEKIT_TOKEN_SERVER_ID');

  /// Production token endpoint (see server/ in this repo).
  static const livekitTokenEndpoint =
      String.fromEnvironment('LIVEKIT_TOKEN_ENDPOINT');

  static bool get cloudinaryReady =>
      cloudinaryCloudName.isNotEmpty && cloudinaryUploadPreset.isNotEmpty;

  static bool get livekitReady =>
      livekitTokenServerId.isNotEmpty || livekitTokenEndpoint.isNotEmpty;

  static const cloudinarySetupHint =
      'Media upload is not configured yet. Run the app with '
      '--dart-define=CLOUDINARY_CLOUD_NAME=... and '
      '--dart-define=CLOUDINARY_UPLOAD_PRESET=... (unsigned preset). '
      'See README setup steps.';

  static const livekitSetupHint =
      'Calls are not configured yet. Create a LiveKit Cloud project, enable '
      'the Development token server in project Settings, then run with '
      '--dart-define=LIVEKIT_TOKEN_SERVER_ID=... See README setup steps.';
}
