import 'package:nativeapi_flutter/nativeapi_flutter.dart';

/// 应用键值持久化抽象
///
/// 生产环境由 `nativeapi` 的 [Preferences] 驱动（Windows Registry / Linux / macOS 原生存储），
/// 测试环境可使用 [InMemoryAppPreferences] 隔离外部状态。
abstract interface class AppPreferences {
  String? getString(String key);
  bool? getBool(String key);
  int? getInt(String key);
  double? getDouble(String key);

  Future<bool> setString(String key, String value);
  Future<bool> setBool(String key, bool value);
  Future<bool> setInt(String key, int value);
  Future<bool> setDouble(String key, double value);
  Future<bool> remove(String key);

  void dispose();
}

/// 基于 `nativeapi` [Preferences] 的原生键值存储实现
class NativeAppPreferences implements AppPreferences {
  NativeAppPreferences({String scope = 'calculator'})
    : _prefs = _createNative(scope);

  final Preferences? _prefs;
  final Map<String, String> _fallback = {};

  static Preferences? _createNative(String scope) {
    try {
      return Preferences.createWithScope(scope) ?? Preferences.create();
    } catch (_) {
      return null;
    }
  }

  String? _readRaw(String key) {
    final prefs = _prefs;
    if (prefs == null) return _fallback[key];
    if (!prefs.contains(key)) return null;
    return prefs.get(key, '');
  }

  bool _writeRaw(String key, String value) {
    final prefs = _prefs;
    if (prefs == null) {
      _fallback[key] = value;
      return true;
    }
    return prefs.set(key, value);
  }

  @override
  String? getString(String key) => _readRaw(key);

  @override
  bool? getBool(String key) {
    final raw = _readRaw(key);
    if (raw == null) return null;
    if (raw == 'true' || raw == '1') return true;
    if (raw == 'false' || raw == '0') return false;
    return null;
  }

  @override
  int? getInt(String key) {
    final raw = _readRaw(key);
    if (raw == null) return null;
    return int.tryParse(raw);
  }

  @override
  double? getDouble(String key) {
    final raw = _readRaw(key);
    if (raw == null) return null;
    return double.tryParse(raw);
  }

  @override
  Future<bool> setString(String key, String value) async =>
      _writeRaw(key, value);

  @override
  Future<bool> setBool(String key, bool value) async =>
      _writeRaw(key, value ? 'true' : 'false');

  @override
  Future<bool> setInt(String key, int value) async =>
      _writeRaw(key, value.toString());

  @override
  Future<bool> setDouble(String key, double value) async =>
      _writeRaw(key, value.toString());

  @override
  Future<bool> remove(String key) async {
    final prefs = _prefs;
    if (prefs == null) {
      _fallback.remove(key);
      return true;
    }
    return prefs.remove(key);
  }

  @override
  void dispose() {
    _prefs?.dispose();
  }
}

/// 内存键值存储实现（用于单元测试与无原生存储环境）
class InMemoryAppPreferences implements AppPreferences {
  InMemoryAppPreferences([Map<String, Object>? initial]) {
    if (initial != null) {
      for (final entry in initial.entries) {
        _store[entry.key] = entry.value.toString();
      }
    }
  }

  final Map<String, String> _store = {};

  @override
  String? getString(String key) => _store[key];

  @override
  bool? getBool(String key) {
    final raw = _store[key];
    if (raw == null) return null;
    if (raw == 'true' || raw == '1') return true;
    if (raw == 'false' || raw == '0') return false;
    return null;
  }

  @override
  int? getInt(String key) {
    final raw = _store[key];
    return raw == null ? null : int.tryParse(raw);
  }

  @override
  double? getDouble(String key) {
    final raw = _store[key];
    return raw == null ? null : double.tryParse(raw);
  }

  @override
  Future<bool> setString(String key, String value) async {
    _store[key] = value;
    return true;
  }

  @override
  Future<bool> setBool(String key, bool value) async {
    _store[key] = value ? 'true' : 'false';
    return true;
  }

  @override
  Future<bool> setInt(String key, int value) async {
    _store[key] = value.toString();
    return true;
  }

  @override
  Future<bool> setDouble(String key, double value) async {
    _store[key] = value.toString();
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    _store.remove(key);
    return true;
  }

  @override
  void dispose() {}
}
