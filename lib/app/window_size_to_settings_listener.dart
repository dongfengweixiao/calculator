import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:nativeapi_flutter/nativeapi_flutter.dart';

import '../settings/app_preferences.dart';
import '../settings/shared_preferences_keys.dart';
import 'native_window_helper.dart';

/// 监听桌面端窗口尺寸/最大化/全屏变化并持久化至 [AppPreferences]
class WindowSizeToSettingsListener {
  WindowSizeToSettingsListener({
    required AppPreferences preferences,
    Window? window,
  }) : _prefs = preferences,
       _window = window;

  final AppPreferences _prefs;
  Window? _window;
  ListenerId? _listenerId;
  Timer? _debounce;
  bool _disposed = false;

  /// 临时暂停窗口尺寸写入（切换置顶模式动画期间）
  bool suspendSaving = false;

  /// 当前是否处于置顶迷你模式（决定尺寸写入普通键还是置顶专用键）
  bool isAlwaysOnTop = false;

  /// 在窗口首次展示前恢复已保存的尺寸/最大化/全屏状态，消除启动尺寸闪烁
  static void restoreSavedGeometry({
    required AppPreferences preferences,
    required Window window,
  }) {
    if (preferences.getBool(SPKeys.saveWindowSize) == null) {
      unawaited(preferences.setBool(SPKeys.saveWindowSize, true));
    }

    if (!(preferences.getBool(SPKeys.saveWindowSize) ?? true)) {
      window.setSize(const Size(340, 540).toNative(), false);
      return;
    }

    if (preferences.getBool(SPKeys.windowFullscreen) ?? false) {
      window.isFullScreen = true;
    } else if (preferences.getBool(SPKeys.windowMaximized) ?? false) {
      window.maximize();
    } else {
      final height = preferences.getInt(SPKeys.windowHeight) ?? 540;
      final width = preferences.getInt(SPKeys.windowWidth) ?? 340;
      window.setSize(
        Size(width.toDouble(), height.toDouble()).toNative(),
        false,
      );
    }
  }

  /// 创建并挂载窗口事件监听器；若启动早期尚无原生窗口句柄，则在首帧后再绑定
  static WindowSizeToSettingsListener register({
    required AppPreferences preferences,
    Window? window,
    void Function(Window window)? onWindowReady,
  }) {
    final listener = WindowSizeToSettingsListener(
      preferences: preferences,
      window: window ?? resolveCurrentWindow(),
    );
    if (listener._window != null) {
      onWindowReady?.call(listener._window!);
      listener._attach();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (listener._disposed) return;
        final resolved = resolveCurrentWindow();
        if (resolved == null) return;
        listener._window = resolved;
        onWindowReady?.call(resolved);
        listener._attach();
      });
    }
    return listener;
  }

  void _attach() {
    if (_disposed || _listenerId != null) return;
    final window = _window;
    if (window == null) return;
    _listenerId = window.addListener(_onWindowEvent);
  }

  bool get _canPersistNormal =>
      !suspendSaving &&
      !isAlwaysOnTop &&
      (_prefs.getBool(SPKeys.saveWindowSize) ?? false);

  bool get _canPersistSize =>
      !suspendSaving && (_prefs.getBool(SPKeys.saveWindowSize) ?? false);

  void _saveSize(Size size) {
    if (!_canPersistSize) return;
    final window = _window;
    if (window != null &&
        (window.isMaximized || window.isFullScreen || window.isMinimized)) {
      return;
    }
    if (isAlwaysOnTop) {
      unawaited(_prefs.setInt(SPKeys.aotWindowHeight, size.height.round()));
      unawaited(_prefs.setInt(SPKeys.aotWindowWidth, size.width.round()));
    } else {
      unawaited(_prefs.setInt(SPKeys.windowHeight, size.height.round()));
      unawaited(_prefs.setInt(SPKeys.windowWidth, size.width.round()));
    }
  }

  void _onWindowEvent(WindowEvent event) {
    if (_disposed) return;
    switch (event) {
      case WindowEnteredFullScreenEvent():
        if (_canPersistNormal) {
          unawaited(_prefs.setBool(SPKeys.windowFullscreen, true));
        }
      case WindowExitedFullScreenEvent():
        if (_canPersistNormal) {
          unawaited(_prefs.setBool(SPKeys.windowFullscreen, false));
        }
      case WindowMaximizedEvent():
        if (_canPersistNormal) {
          unawaited(_prefs.setBool(SPKeys.windowMaximized, true));
        }
      case WindowRestoredEvent():
        if (_canPersistNormal && !(_window?.isMaximized ?? false)) {
          unawaited(_prefs.setBool(SPKeys.windowMaximized, false));
        }
      case WindowResizedEvent(:final newSize):
        if (!_canPersistSize) return;
        final next = newSize.toSize();
        _debounce?.cancel();
        _debounce = Timer(const Duration(milliseconds: 300), () {
          _saveSize(next);
        });
      default:
        break;
    }
  }

  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    if (_listenerId != null) {
      _window?.removeListener(_listenerId!);
      _listenerId = null;
    }
    _window?.dispose();
    _window = null;
  }
}
