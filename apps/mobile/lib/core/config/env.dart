import 'package:flutter/foundation.dart';

/// API endpoint configuration.
///
/// Override at build time:
///   flutter run --dart-define=API_URL=http://192.168.1.10:8080
///
/// The Go backend serves `/api/v1` (see backend routes).
abstract final class Env {
  static const String _override = String.fromEnvironment('API_URL');

  static String get apiBaseUrl {
    if (_override.isNotEmpty) return _override.replaceAll(RegExp(r'/$'), '');
    // Web (widget previews, devtools) talks to the deployed API: the browser
    // cannot reach a phone-loopback alias, and the production host is the only
    // origin that also sends CORS headers.
    if (kIsWeb) return 'https://api-enzn.nnez.my.id';
    // Android emulator maps the host loopback to 10.0.2.2.
    final host = defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    return 'http://$host:8080';
  }

  static const String apiPrefix = '/api/v1';

  /// Long enough for a cold Neon connection, short enough that a dead network
  /// shows the retry state instead of a spinner forever.
  static const Duration requestTimeout = Duration(seconds: 12);

  static const String appVersion = '2.0.4';

  /// Native APK update channel (GitHub release assets).
  static const String releaseRepo = 'nnez17/EnznrinnApp';
}
