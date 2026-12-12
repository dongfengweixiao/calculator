import 'dart:async';
import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import '../extensions/target_platform_x.dart';
import '../settings/shared_preferences_keys.dart';

class WindowSizeToSettingsListener implements WindowListener {
  WindowSizeToSettingsListener({
    required SharedPreferences sharedPreferences,
    required WindowManager windowManager,
  }) : _sp = sharedPreferences,
       _wm = windowManager;

  final SharedPreferences _sp;
  final WindowManager _wm;

  /// 临时暂停窗口尺寸写入（切换置顶模式动画期间）
  bool suspendSaving = false;

  /// 当前是否处于置顶迷你模式（决定尺寸写入普通键还是置顶专用键）
  bool isAlwaysOnTop = false;

  /// 在窗口首次展示（show）之前恢复已保存的尺寸/最大化/全屏状态，消除启动尺寸闪烁
  static Future<void> restoreSavedGeometry({
    required SharedPreferences sharedPreferences,
    required WindowManager windowManager,
  }) async {
    final sp = sharedPreferences;
    if (sp.getBool(SPKeys.saveWindowSize) == null) {
      await sp.setBool(SPKeys.saveWindowSize, true);
    }

    if (!(sp.getBool(SPKeys.saveWindowSize) ?? true)) {
      await windowManager.setSize(const Size(340, 540));
      return;
    }

    if (sp.getBool(SPKeys.windowFullscreen) ?? false) {
      await windowManager.setFullScreen(true);
    } else if (sp.getBool(SPKeys.windowMaximized) ?? false) {
      await windowManager.maximize();
    } else {
      final height = sp.getInt(SPKeys.windowHeight) ?? 540;
      final width = sp.getInt(SPKeys.windowWidth) ?? 340;
      await windowManager.setSize(Size(width.toDouble(), height.toDouble()));
    }
  }

  static Future<WindowSizeToSettingsListener> register({
    required SharedPreferences sharedPreferences,
    required WindowManager windowManager,
  }) async {
    final listener = WindowSizeToSettingsListener(
      sharedPreferences: sharedPreferences,
      windowManager: windowManager,
    );
    windowManager.addListener(listener);
    return listener;
  }

  bool get _canPersistNormal =>
      !suspendSaving &&
      !isAlwaysOnTop &&
      (_sp.getBool(SPKeys.saveWindowSize) ?? false);

  bool get _canPersistSize =>
      !suspendSaving && (_sp.getBool(SPKeys.saveWindowSize) ?? false);

  Future<void> _saveCurrentSize() async {
    if (!_canPersistSize) return;
    final size = await _wm.getSize();
    if (!_canPersistSize) return;
    if (isAlwaysOnTop) {
      await _sp.setInt(SPKeys.aotWindowHeight, size.height.toInt());
      await _sp.setInt(SPKeys.aotWindowWidth, size.width.toInt());
    } else {
      await _sp.setInt(SPKeys.windowHeight, size.height.toInt());
      await _sp.setInt(SPKeys.windowWidth, size.width.toInt());
    }
  }

  @override
  void onWindowBlur() {}

  @override
  void onWindowClose() {}

  @override
  void onWindowDocked() {}

  @override
  void onWindowEnterFullScreen() {
    if (_canPersistNormal) {
      _sp.setBool(SPKeys.windowFullscreen, true);
    }
  }

  @override
  void onWindowEvent(String eventName) {}

  @override
  void onWindowFocus() {}

  @override
  void onWindowLeaveFullScreen() {
    if (_canPersistNormal) {
      _sp.setBool(SPKeys.windowFullscreen, false);
    }
  }

  @override
  void onWindowMaximize() {
    if (_canPersistNormal) {
      _sp.setBool(SPKeys.windowMaximized, true);
    }
  }

  @override
  void onWindowMinimize() {}

  @override
  void onWindowMove() {}

  @override
  void onWindowMoved() {}

  // Linux 缺少 onWindowResized 回调，需对 onWindowResize 防抖
  Timer? _debounce;

  void dispose() {
    _debounce?.cancel();
    _wm.removeListener(this);
  }

  @override
  void onWindowResize() {
    if (!_canPersistSize) return;
    if (isLinux) {
      if (_debounce?.isActive ?? false) _debounce?.cancel();
      _debounce = Timer(const Duration(seconds: 2), () {
        _saveCurrentSize();
      });
    }
  }

  @override
  void onWindowResized() {
    if (!_canPersistSize) return;
    if (isMacOS || isWindows) {
      _saveCurrentSize();
    }
  }

  @override
  void onWindowRestore() {}

  @override
  void onWindowUndocked() {}

  @override
  void onWindowUnmaximize() {
    if (_canPersistNormal) {
      _sp.setBool(SPKeys.windowMaximized, false);
    }
  }
}
