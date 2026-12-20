/// Build-time configuration.
///
/// Cloudinary cloud name + unsigned upload preset are public client
/// values (safe to ship, no API secret), so they are embedded as
/// defaults and media upload works out of the box. They can still be
/// overridden at build time:
/// flutter run --dart-define=CLOUDINARY_CLOUD_NAME=xxx
///             --dart-define=CLOUDINARY_UPLOAD_PRESET=chatflow_unsigned
///             --dart-define=LIVEKIT_TOKEN_SERVER_ID=xxxx
class AppConfig {
  static const _cloudinaryCloudNameEnv =
      String.fromEnvironment('CLOUDINARY_CLOUD_NAME');
  static const _cloudinaryUploadPresetEnv =
      String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET');

  /// Empty --dart-define values (e.g. unset CI secrets) fall back to
  /// the embedded public defaults instead of disabling uploads.
  static String get cloudinaryCloudName =>
      _cloudinaryCloudNameEnv.isEmpty ? 'jfjrlmke' : _cloudinaryCloudNameEnv;

  static String get cloudinaryUploadPreset => _cloudinaryUploadPresetEnv.isEmpty
      ? 'chatflow_unsigned'
      : _cloudinaryUploadPresetEnv;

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
      'Media upload failed. Check your connection and try again.';

  static const livekitSetupHint =
      'Calls are not configured yet. Create a LiveKit Cloud project, enable '
      'the Development token server in project Settings, then run with '
      '--dart-define=LIVEKIT_TOKEN_SERVER_ID=... See README setup steps.';
}
