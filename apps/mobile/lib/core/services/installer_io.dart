import 'dart:io';

import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import 'installer.dart';

/// Android (and any `dart:io` platform): download to the cache dir, then fire
/// the system package installer.
ApkInstaller createPlatformInstaller() => const _IoInstaller();

class _IoInstaller implements ApkInstaller {
  const _IoInstaller();

  @override
  bool get supported => Platform.isAndroid;

  @override
  Future<void> downloadAndInstall(
    Dio dio,
    String url, {
    void Function(double progress)? onProgress,
  }) async {
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/update.apk';
    final file = File(path);
    if (await file.exists()) await file.delete();

    await dio.download(
      url,
      path,
      onReceiveProgress: (received, total) {
        if (total > 0) onProgress?.call(received / total);
      },
    );

    await OpenFilex.open(
      path,
      type: 'application/vnd.android.package-archive',
    );
  }
}
