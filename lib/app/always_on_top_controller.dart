import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import '../app_config.dart';
import '../settings/shared_preferences_keys.dart';
import 'window_size_to_settings_listener.dart';

/// 管理桌面端「保持在最前面」（紧凑叠加层）窗口状态与尺寸持久化
///
/// 与 [CalculatorModel] 解耦，具备异步重入串行化保护，防止快速点击导致
/// `_savedNormalSize` 或 `suspendSaving` 状态错乱。
class AlwaysOnTopController {
  AlwaysOnTopController({
    required WindowManager windowManager,
    required SharedPreferences sharedPreferences,
    required WindowSizeToSettingsListener sizeListener,
  }) : _wm = windowManager,
       _sp = sharedPreferences,
       _sizeListener = sizeListener;

  static const Size defaultAotSize = Size(320, 394);
  static const Size minAotSize = Size(240, 260);
  static const Size minNormalSize = Size(320, 500);

  final WindowManager _wm;
  final SharedPreferences _sp;
  final WindowSizeToSettingsListener _sizeListener;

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
    _sizeListener.suspendSaving = true;
    try {
      if (enable) {
        if (await _wm.isMaximized()) {
          await _wm.unmaximize();
        }
        _savedNormalSize = await _wm.getSize();
        _sizeListener.isAlwaysOnTop = true;

        final aotW =
            _sp.getInt(SPKeys.aotWindowWidth)?.toDouble() ??
            defaultAotSize.width;
        final aotH =
            _sp.getInt(SPKeys.aotWindowHeight)?.toDouble() ??
            defaultAotSize.height;

        await _wm.setAlwaysOnTop(true);
        await _wm.setMinimumSize(minAotSize);
        await _wm.setSize(
          Size(
            aotW.clamp(minAotSize.width, 800.0),
            aotH.clamp(minAotSize.height, 800.0),
          ),
        );
      } else {
        _sizeListener.isAlwaysOnTop = false;
        await _wm.setAlwaysOnTop(false);
        await _wm.setMinimumSize(minNormalSize);
        if (_savedNormalSize != null) {
          await _wm.setSize(_savedNormalSize!);
          _savedNormalSize = null;
        }
      }
    } catch (_) {
      // 忽略底层平台窗口 API 的偶发异常，确保状态恢复
    } finally {
      _sizeListener.suspendSaving = false;
    }
  }
}
