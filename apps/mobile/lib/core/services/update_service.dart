import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:enznrinn/core/config/env.dart';
import 'package:enznrinn/core/services/installer.dart';

class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.url,
    required this.notes,
  });

  final String version;
  final String url;
  final String notes;
}

/// Native APK update channel: reads the GitHub release assets the existing CI
/// publishes, downloads the APK and hands it to the system installer.
///
/// The download/install half is behind [installer] because it needs `dart:io`;
/// the web build (widget previews, devtools) gets a no-op implementation, so
/// this file compiles everywhere.
class UpdateService {
  UpdateService({Dio? dio, ApkInstaller? installer})
    : _dio = dio ?? Dio(),
      _installer = installer ?? createInstaller();

  final Dio _dio;
  final ApkInstaller _installer;

  String _currentVersion = Env.appVersion;

  Future<String> currentVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      _currentVersion = info.version.isEmpty ? Env.appVersion : info.version;
    } catch (_) {
      // Fall back to the bundled version when the platform channel is absent.
    }
    return _currentVersion;
  }

  /// `null` when there is no newer release (or the platform cannot install).
  Future<UpdateInfo?> check() async {
    if (!_installer.supported) return null;
    try {
      final res = await _dio.get<List<dynamic>>(
        'https://api.github.com/repos/${Env.releaseRepo}/releases',
        queryParameters: {'per_page': 1},
        options: Options(headers: {'Accept': 'application/vnd.github+json'}),
      );
      final releases = res.data;
      if (releases == null || releases.isEmpty) return null;
      final release = releases.first as Map<String, dynamic>;
      final assets = (release['assets'] as List<dynamic>? ?? const []);
      final apk = assets
          .cast<Map<String, dynamic>>()
          .where((a) => (a['name'] as String? ?? '').endsWith('.apk'));
      if (apk.isEmpty) return null;
      final latest = (release['tag_name'] as String? ?? '').replaceFirst(
        'v',
        '',
      );
      final current = await currentVersion();
      if (latest.isEmpty || !isNewer(latest, current)) return null;
      return UpdateInfo(
        version: latest,
        url: apk.first['browser_download_url'] as String,
        notes: (release['body'] as String?) ?? '',
      );
    } catch (_) {
      return null;
    }
  }

  /// Downloads to the cache dir and fires the system installer intent.
  Future<void> downloadAndInstall(
    String url, {
    void Function(double progress)? onProgress,
  }) => _installer.downloadAndInstall(_dio, url, onProgress: onProgress);

  static bool isNewer(String a, String b) {
    final pa = a.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final pb = b.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    for (var i = 0; i < (pa.length > pb.length ? pa.length : pb.length); i++) {
      final x = i < pa.length ? pa[i] : 0;
      final y = i < pb.length ? pb[i] : 0;
      if (x != y) return x > y;
    }
    return false;
  }
}
