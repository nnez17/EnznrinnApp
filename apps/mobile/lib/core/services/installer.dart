import 'package:dio/dio.dart';

import 'installer_stub.dart'
    if (dart.library.io) 'installer_io.dart'
    if (dart.library.js_interop) 'installer_stub.dart';

/// Downloads an APK and hands it to the platform installer.
///
/// Only Android has a native installer, so the implementation is chosen at
/// compile time: `dart:io` for mobile/desktop, a stub on web. Keeping the
/// `dart:io` import in its own file is what lets the rest of the app (and the
/// widget previewer, which runs on web) compile.
abstract interface class ApkInstaller {
  /// Whether this platform can install a downloaded package at all.
  bool get supported;

  Future<void> downloadAndInstall(
    Dio dio,
    String url, {
    void Function(double progress)? onProgress,
  });
}

ApkInstaller createInstaller() => createPlatformInstaller();
