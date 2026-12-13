import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/theme/app_icons.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/target_platform_x.dart';
import '../../features/calculators/calculator_model.dart';
import '../../features/calculators/widgets/shared_buttons.dart';
import '../../l10n/l10n.dart';
import '../app_model.dart';

/// 窗口顶部独立标题栏（对标微软计算器 TitleBar.xaml，高度 32px）
///
/// 仅承担：
/// 1. 显示应用名称（常规模式）或在置顶迷你模式下显示退出置顶按钮
/// 2. 拖拽移动 / 双击最大化窗口
/// 3. 容纳最小化 / 最大化(还原) / 关闭按钮
class AppTitleBar extends StatelessWidget with WatchItMixin {
  const AppTitleBar({super.key});

  static const double height = 32.0;

  @override
  Widget build(BuildContext context) {
    final showControls =
        watchPropertyValue((AppModel m) => m.showWindowControls) &&
        (isWindows || isLinux);
    final isAlwaysOnTop = watchPropertyValue(
      (CalculatorModel m) => m.isAlwaysOnTop,
    );
    final bgColor = context.theme.scaffoldBackgroundColor;
    final fgColor = context.colorScheme.onSurface;
    final l10n = context.l10n;

    return Material(
      color: bgColor,
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            if (isMacOS) const SizedBox(width: 72),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: isAlwaysOnTop
                  ? Tooltip(
                      message: l10n.backToFullView,
                      child: SizedBox(
                        width: 46,
                        height: height,
                        child: TextButton(
                          onPressed: () =>
                              di<CalculatorModel>().setAlwaysOnTop(false),
                          style: CalcButtonStyles.subtle(context),
                          child: const Icon(
                            CalculatorIcons.exitAlwaysOnTop,
                            size: 14,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onDoubleTap: isAlwaysOnTop
                    ? null
                    : () async {
                        if (await windowManager.isMaximized()) {
                          await windowManager.unmaximize();
                        } else {
                          await windowManager.maximize();
                        }
                      },
                child: DragToMoveArea(
                  child: Container(
                    height: height,
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.only(
                      left: isAlwaysOnTop ? 4 : 16,
                      right: 8,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: isAlwaysOnTop
                          ? const SizedBox.shrink(key: ValueKey('aot-title'))
                          : Row(
                              key: const ValueKey('full-title'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/logo.png',
                                  width: 16,
                                  height: 16,
                                  filterQuality: FilterQuality.medium,
                                ),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    l10n.appTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.normal,
                                      color: fgColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
            if (showControls)
              _TitleBarWindowControls(
                foregroundColor: fgColor,
                height: height,
                compact: isAlwaysOnTop,
              ),
          ],
        ),
      ),
    );
  }
}

class _TitleBarWindowControls extends StatefulWidget {
  const _TitleBarWindowControls({
    required this.foregroundColor,
    required this.height,
    this.compact = false,
  });

  final Color foregroundColor;
  final double height;
  final bool compact;

  @override
  State<_TitleBarWindowControls> createState() =>
      _TitleBarWindowControlsState();
}

class _TitleBarWindowControlsState extends State<_TitleBarWindowControls>
    with WindowListener {
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _syncMaximized();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  Future<void> _syncMaximized() async {
    final maximized = await windowManager.isMaximized();
    if (mounted) {
      setState(() => _isMaximized = maximized);
    }
  }

  @override
  void onWindowMaximize() {
    if (mounted) setState(() => _isMaximized = true);
  }

  @override
  void onWindowUnmaximize() {
    if (mounted) setState(() => _isMaximized = false);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: widget.compact
              ? const SizedBox.shrink()
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _TitleBarControlButton(
                      icon: Icons.remove,
                      iconSize: 14,
                      foregroundColor: widget.foregroundColor,
                      height: widget.height,
                      onPressed: () => windowManager.minimize(),
                    ),
                    _TitleBarControlButton(
                      icon: _isMaximized
                          ? Icons.filter_none_rounded
                          : Icons.crop_square_rounded,
                      iconSize: _isMaximized ? 11 : 13,
                      foregroundColor: widget.foregroundColor,
                      height: widget.height,
                      onPressed: () async {
                        if (_isMaximized) {
                          await windowManager.unmaximize();
                        } else {
                          await windowManager.maximize();
                        }
                      },
                    ),
                  ],
                ),
        ),
        _TitleBarControlButton(
          icon: Icons.close_rounded,
          iconSize: 15,
          foregroundColor: widget.foregroundColor,
          height: widget.height,
          isClose: true,
          onPressed: () => windowManager.close(),
        ),
      ],
    );
  }
}

class _TitleBarControlButton extends StatefulWidget {
  const _TitleBarControlButton({
    required this.icon,
    required this.foregroundColor,
    required this.onPressed,
    required this.height,
    this.isClose = false,
    this.iconSize = 14,
  });

  final IconData icon;
  final Color foregroundColor;
  final VoidCallback onPressed;
  final double height;
  final bool isClose;
  final double iconSize;

  @override
  State<_TitleBarControlButton> createState() => _TitleBarControlButtonState();
}

class _TitleBarControlButtonState extends State<_TitleBarControlButton> {
  static const double _controlWidth = 46.0;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hoverBg = widget.isClose
        ? const Color(0xFFE81123)
        : widget.foregroundColor.withValues(alpha: 0.08);
    final iconColor = widget.isClose && _hovered
        ? Colors.white
        : widget.foregroundColor;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: Container(
          width: _controlWidth,
          height: widget.height,
          color: _hovered ? hoverBg : Colors.transparent,
          alignment: Alignment.center,
          child: Icon(widget.icon, size: widget.iconSize, color: iconColor),
        ),
      ),
    );
  }
}
