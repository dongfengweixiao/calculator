import 'package:github/github.dart';
import 'package:nativeapi_flutter/nativeapi_flutter.dart';
import 'package:safe_change_notifier/safe_change_notifier.dart';

import '../app_config.dart';
import '../extensions/target_platform_x.dart';
import 'android_platform_bridge.dart';

class AppModel extends SafeChangeNotifier {
  AppModel({required String version, required GitHub gitHub})
    : _version = version,
      _gitHub = gitHub;

  static const String fallbackVersion = '1.0.1';

  /// 通过 `nativeapi` [AppInfo]（Android 经由原生桥接）读取应用版本号，失败时回退至默认版本
  static String resolveAppVersion() {
    if (isAndroid) {
      final androidVersion = AndroidPlatformBridge.cachedVersion;
      if (androidVersion != null && androidVersion.isNotEmpty) {
        return androidVersion;
      }
    }
    try {
      final raw = AppInfo.instance.getVersion()?.trim();
      if (raw != null && raw.isNotEmpty) {
        return raw;
      }
    } catch (_) {
      // 单元测试或无版本元数据环境下回退
    }
    return fallbackVersion;
  }

  bool get showWindowControls => true;

  final String _version;
  String get version => _version;

  final GitHub _gitHub;

  Future<List<Contributor>> getContributors() async {
    final list = await _gitHub.repositories
        .listContributors(RepositorySlug.full(AppConfig.gitHubShortLink))
        .where((c) => c.type == 'User')
        .toList()
        .timeout(const Duration(seconds: 10));
    return list;
  }
}
