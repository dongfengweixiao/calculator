import 'dart:async';

import '../common/logging.dart';
import 'app_preferences.dart';

class SettingsService {
  SettingsService({required AppPreferences preferences})
    : _preferences = preferences;

  final AppPreferences _preferences;
  final _propertiesChangedController = StreamController<bool>.broadcast();
  Stream<bool> get propertiesChanged => _propertiesChangedController.stream;

  bool notify(bool saved) {
    if (saved) _propertiesChangedController.add(true);
    return saved;
  }

  String? getString(String key) {
    try {
      return _preferences.getString(key);
    } on Exception catch (e, s) {
      printMessageInDebugMode(e, trace: s);
      return null;
    }
  }

  bool? getBool(String key) {
    try {
      return _preferences.getBool(key);
    } on Exception catch (e, s) {
      printMessageInDebugMode(e, trace: s);
      return null;
    }
  }

  double? getDouble(String key) {
    try {
      return _preferences.getDouble(key);
    } on Exception catch (e, s) {
      printMessageInDebugMode(e, trace: s);
      return null;
    }
  }

  int? getInt(String key) {
    try {
      return _preferences.getInt(key);
    } on Exception catch (e, s) {
      printMessageInDebugMode(e, trace: s);
      return null;
    }
  }

  Future<bool> setValue(String key, dynamic value) async {
    try {
      if (value == null) {
        return notify(await _preferences.remove(key));
      }
      return notify(await switch (value) {
        (bool _) => _preferences.setBool(key, value),
        (String _) => _preferences.setString(key, value),
        (int _) => _preferences.setInt(key, value),
        (double _) => _preferences.setDouble(key, value),
        _ => Future.error('Unsupported value type: ${value.runtimeType}'),
      });
    } on Exception catch (e, s) {
      printMessageInDebugMode(e, trace: s);
      return Future.error(e, s);
    }
  }

  Future<void> dispose() async => _propertiesChangedController.close();
}
