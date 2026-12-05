import 'package:dio/dio.dart';

import 'installer.dart';

/// Web (and any platform without a native installer): nothing to install, and
/// no `dart:io` to import.
ApkInstaller createPlatformInstaller() => const _UnsupportedInstaller();

class _UnsupportedInstaller implements ApkInstaller {
  const _UnsupportedInstaller();

  @override
  bool get supported => false;

  @override
  Future<void> downloadAndInstall(
    Dio dio,
    String url, {
    void Function(double progress)? onProgress,
  }) async {}
}
