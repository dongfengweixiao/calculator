import 'dart:async';

import 'package:flutter/animation.dart';
import 'package:nativeapi_flutter/nativeapi_flutter.dart';

import '../app_config.dart';
import '../settings/app_preferences.dart';
import '../settings/shared_preferences_keys.dart';
import 'native_window_helper.dart';
import 'window_size_to_settings_listener.dart';

/// 管理桌面端「保持在最前面」（紧凑叠加层）窗口状态与尺寸持久化
///
/// 与 [CalculatorModel] 解耦，具备异步重入串行化保护，防止快速点击导致
/// `_savedNormalSize` 或 `suspendSaving` 状态错乱。
class AlwaysOnTopController {
  AlwaysOnTopController({
    required AppPreferences preferences,
    required WindowSizeToSettingsListener sizeListener,
    Window? Function()? windowProvider,
  }) : _prefs = preferences,
       _sizeListener = sizeListener,
       _windowProvider = windowProvider ?? resolveCurrentWindow;

  static const Size defaultAotSize = Size(320, 394);
  static const Size minAotSize = Size(240, 260);
  static const Size minNormalSize = Size(320, 500);
  static const Duration _resizeDuration = Duration(milliseconds: 200);
  static const Duration _frameStep = Duration(milliseconds: 14);

  final AppPreferences _prefs;
  final WindowSizeToSettingsListener _sizeListener;
  final Window? Function() _windowProvider;

  Size? _savedNormalSize;
  bool _appliedState = false;
  bool? _pendingTarget;
  bool _processing = false;

  Future<void> setAlwaysOnTop(bool enable) async {
    if (!AppConfig.windowManagerImplemented) return;
    _pendingTarget = enable;
    if (_processing) return;

    _processing = true;
    try {
      while (_pendingTarget != null) {
        final target = _pendingTarget!;
        _pendingTarget = null;
        if (target == _appliedState) continue;
        await _apply(target);
        _appliedState = target;
      }
    } finally {
      _processing = false;
    }
  }

  Future<void> _apply(bool enable) async {
    final window = _windowProvider();
    if (window == null) return;

    _sizeListener.suspendSaving = true;
    try {
      if (enable) {
        if (window.isMaximized) {
          window.unmaximize();
        }
        _savedNormalSize = window.size.toSize();
        _sizeListener.isAlwaysOnTop = true;

        final aotW =
            _prefs.getInt(SPKeys.aotWindowWidth)?.toDouble() ??
            defaultAotSize.width;
        final aotH =
            _prefs.getInt(SPKeys.aotWindowHeight)?.toDouble() ??
            defaultAotSize.height;
        final targetSize = Size(
          aotW.clamp(minAotSize.width, 800.0),
          aotH.clamp(minAotSize.height, 800.0),
        );

        window.isAlwaysOnTop = true;
        window.isMaximizable = false;
        window.minimumSize = minAotSize.toNative();
        await _animateWindowSize(window, _savedNormalSize!, targetSize);
      } else {
        _sizeListener.isAlwaysOnTop = false;
        window.isAlwaysOnTop = false;
        window.isMaximizable = true;
        if (_savedNormalSize != null) {
          final currentSize = window.size.toSize();
          final targetSize = Size(
            _savedNormalSize!.width.clamp(minNormalSize.width, 4096.0),
            _savedNormalSize!.height.clamp(minNormalSize.height, 4096.0),
          );
          await _animateWindowSize(window, currentSize, targetSize);
          _savedNormalSize = null;
        }
        // 在窗口平滑放大完成后再恢复普通最小尺寸约束，避免动画开始前瞬间跳变
        window.minimumSize = minNormalSize.toNative();
      }
    } catch (_) {
      // 忽略底层平台窗口 API 的偶发异常，确保状态恢复
    } finally {
      window.dispose();
      _sizeListener.suspendSaving = false;
    }
  }

  Future<void> _animateWindowSize(Window window, Size from, Size to) async {
    if ((from.width - to.width).abs() < 1 &&
        (from.height - to.height).abs() < 1) {
      window.setSize(to.toNative(), false);
      return;
    }

    final totalMs = _resizeDuration.inMilliseconds;
    final sw = Stopwatch()..start();
    while (sw.elapsedMilliseconds < totalMs) {
      if (_pendingTarget != null) return;
      final t = (sw.elapsedMilliseconds / totalMs).clamp(0.0, 1.0);
      final eased = Curves.easeOutCubic.transform(t);
      final next = Size.lerp(from, to, eased)!;
      window.setSize(next.toNative(), false);
      await Future<void>.delayed(_frameStep);
    }
    if (_pendingTarget == null) {
      window.setSize(to.toNative(), false);
    }
  }
}
