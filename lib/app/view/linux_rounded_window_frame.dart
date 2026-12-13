import 'package:material_ui/material_ui.dart';
import 'package:nativeapi_flutter/nativeapi_flutter.dart';

import '../../app_config.dart';
import '../../extensions/target_platform_x.dart';
import '../native_window_helper.dart';

/// Linux 原生 CSD 无标题栏窗口的四角圆角裁剪容器
///
/// 与 `linux/runner/my_application.cc` 中 GTK3 CSS 的 `12px` 圆角保持一致；
/// 最大化或全屏时自动切换为直角，非 Linux 平台直接透传子组件。
class LinuxRoundedWindowFrame extends StatefulWidget {
  const LinuxRoundedWindowFrame({super.key, required this.child});

  static const double cornerRadius = 12.0;

  final Widget child;

  @override
  State<LinuxRoundedWindowFrame> createState() =>
      _LinuxRoundedWindowFrameState();
}

class _LinuxRoundedWindowFrameState extends State<LinuxRoundedWindowFrame> {
  Window? _window;
  ListenerId? _listenerId;
  bool _isMaximized = false;
  bool _isFullScreen = false;

  bool get _enabled => isLinux && AppConfig.windowManagerImplemented;

  @override
  void initState() {
    super.initState();
    if (!_enabled) return;
    _attachWindow();
    if (_window == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _window != null) return;
        _attachWindow();
      });
    }
  }

  void _attachWindow() {
    final window = resolveCurrentWindow();
    if (window == null) return;
    _window = window;
    _syncStateFromWindow(window);
    _listenerId = window.addListener(_onWindowEvent);
  }

  void _syncStateFromWindow(Window window) {
    final maximized = window.isMaximized;
    final fullScreen = window.isFullScreen;
    if (maximized == _isMaximized && fullScreen == _isFullScreen) return;
    if (mounted) {
      setState(() {
        _isMaximized = maximized;
        _isFullScreen = fullScreen;
      });
    } else {
      _isMaximized = maximized;
      _isFullScreen = fullScreen;
    }
  }

  void _onWindowEvent(WindowEvent event) {
    if (!mounted) return;
    switch (event) {
      case WindowMaximizedEvent():
        if (!_isMaximized) setState(() => _isMaximized = true);
      case WindowRestoredEvent():
        final window = _window;
        if (window != null) _syncStateFromWindow(window);
      case WindowEnteredFullScreenEvent():
        if (!_isFullScreen) setState(() => _isFullScreen = true);
      case WindowExitedFullScreenEvent():
        if (_isFullScreen) setState(() => _isFullScreen = false);
      default:
        break;
    }
  }

  @override
  void dispose() {
    if (_listenerId != null) {
      _window?.removeListener(_listenerId!);
      _listenerId = null;
    }
    _window?.dispose();
    _window = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_enabled || _isMaximized || _isFullScreen) {
      return widget.child;
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(LinuxRoundedWindowFrame.cornerRadius),
      clipBehavior: Clip.antiAlias,
      child: widget.child,
    );
  }
}
