import 'dart:async';

import 'package:flutter/services.dart';

import '../settings/app_preferences.dart';

/// Android 原生能力桥接层（通过 `MainActivity.kt` 暴露的轻量 MethodChannel）
///
/// 补齐 `cnativeapi 0.6.3` 在 Android 端尚未实现的 `Preferences`、`UrlOpener` 与 `AppInfo.getVersion()`。
class AndroidPlatformBridge {
  AndroidPlatformBridge._();

  static const MethodChannel _channel = MethodChannel(
    'io.github.dongfengweixiao.calculator/android_platform',
  );

  static String? _cachedVersion;
  static String? get cachedVersion => _cachedVersion;

  static Future<Map<String, String>> loadAllPrefs() async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>(
        'getAllPrefs',
      );
      if (raw == null) return <String, String>{};
      return {
        for (final entry in raw.entries)
          if (entry.key is String && entry.value != null)
            entry.key! as String: entry.value.toString(),
      };
    } catch (_) {
      return <String, String>{};
    }
  }

  static Future<bool> setPref(String key, String value) async {
    try {
      final ok = await _channel.invokeMethod<bool>('setPref', {
        'key': key,
        'value': value,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> removePref(String key) async {
    try {
      final ok = await _channel.invokeMethod<bool>('removePref', {'key': key});
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> loadAppVersion() async {
    try {
      final version = await _channel.invokeMethod<String>('getAppVersion');
      final trimmed = version?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        _cachedVersion = trimmed;
        return trimmed;
      }
    } catch (_) {
      // 忽略异常，由 AppModel 回退默认版本
    }
    return null;
  }

  static Future<bool> openUrl(String url) async {
    try {
      final ok = await _channel.invokeMethod<bool>('openUrl', {'url': url});
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }
}

/// 基于 Android 原生 `SharedPreferences` 桥接的键值存储实现
///
/// 启动阶段一次性预加载所有键值对至内存缓存，保证所有同步读取接口零阻塞，
/// 写入/删除操作立即更新缓存并异步持久化至 Android 原生存储。
class AndroidAppPreferences implements AppPreferences {
  AndroidAppPreferences({
    Map<String, String>? initialValues,
    Future<bool> Function(String key, String value)? onPersistSet,
    Future<bool> Function(String key)? onPersistRemove,
  }) : _cache = Map<String, String>.from(initialValues ?? const {}),
       _onPersistSet = onPersistSet ?? AndroidPlatformBridge.setPref,
       _onPersistRemove = onPersistRemove ?? AndroidPlatformBridge.removePref;

  final Map<String, String> _cache;
  final Future<bool> Function(String key, String value) _onPersistSet;
  final Future<bool> Function(String key) _onPersistRemove;

  static Future<AndroidAppPreferences> create() async {
    final initial = await AndroidPlatformBridge.loadAllPrefs();
    return AndroidAppPreferences(initialValues: initial);
  }

  @override
  String? getString(String key) => _cache[key];

  @override
  bool? getBool(String key) {
    final raw = _cache[key];
    if (raw == null) return null;
    if (raw == 'true' || raw == '1') return true;
    if (raw == 'false' || raw == '0') return false;
    return null;
  }

  @override
  int? getInt(String key) {
    final raw = _cache[key];
    return raw == null ? null : int.tryParse(raw);
  }

  @override
  double? getDouble(String key) {
    final raw = _cache[key];
    return raw == null ? null : double.tryParse(raw);
  }

  Future<bool> _writeRaw(String key, String value) {
    _cache[key] = value;
    return _onPersistSet(key, value);
  }

  @override
  Future<bool> setString(String key, String value) => _writeRaw(key, value);

  @override
  Future<bool> setBool(String key, bool value) =>
      _writeRaw(key, value ? 'true' : 'false');

  @override
  Future<bool> setInt(String key, int value) =>
      _writeRaw(key, value.toString());

  @override
  Future<bool> setDouble(String key, double value) =>
      _writeRaw(key, value.toString());

  @override
  Future<bool> remove(String key) {
    _cache.remove(key);
    return _onPersistRemove(key);
  }

  @override
  void dispose() {}
}
