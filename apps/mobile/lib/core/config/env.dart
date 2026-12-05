import 'dart:io' show Platform;

/// API endpoint configuration.
///
/// Override at build time:
///   flutter run --dart-define=API_URL=http://192.168.1.10:8080
///
/// The Go backend is unchanged; it serves `/api/v1` (see backend routes).
abstract final class Env {
  static const String _override = String.fromEnvironment('API_URL');

  static String get apiBaseUrl {
    if (_override.isNotEmpty) return _override.replaceAll(RegExp(r'/$'), '');
    // Android emulator maps the host loopback to 10.0.2.2.
    final host = Platform.isAndroid ? '10.0.2.2' : 'localhost';
    return 'http://$host:8080';
  }

  static const String apiPrefix = '/api/v1';
  static const Duration requestTimeout = Duration(seconds: 15);

  static const String appVersion = '2.0.0';

  /// Native APK update channel (GitHub release assets).
  static const String releaseRepo = 'nnez17/SavingsApp';
}
