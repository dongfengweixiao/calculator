import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

/// 换算值展示组件（模仿微软计算器 UnitConverter CalculationResult）
///
/// 选中项使用 SemiBold，未选中项使用 Light；左对齐并自动缩放字号，
/// 支持 Tab 键盘聚焦与 Space/Enter 切换激活行，以及右键/长按复制粘贴。
class ConverterDisplay extends StatefulWidget {
  final String value;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onCopy;
  final VoidCallback? onPaste;

  const ConverterDisplay({
    super.key,
    required this.value,
    this.isSelected = false,
    this.onTap,
    this.onCopy,
    this.onPaste,
  });

  @override
  State<ConverterDisplay> createState() => _ConverterDisplayState();
}

class _ConverterDisplayState extends State<ConverterDisplay> {
  bool _hovered = false;
  bool _focused = false;

  Future<void> _showContextMenu(BuildContext context, Offset globalPos) async {
    if (widget.onCopy == null && widget.onPaste == null) return;
    final l10n = context.l10n;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(globalPos.dx, globalPos.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      items: [
        if (widget.onCopy != null)
          PopupMenuItem(value: 'copy', child: Text(l10n.copy)),
        if (widget.onPaste != null)
          PopupMenuItem(value: 'paste', child: Text(l10n.paste)),
      ],
    );
    if (choice == 'copy') {
      widget.onCopy?.call();
    } else if (choice == 'paste') {
      widget.onPaste?.call();
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.space ||
            event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
      widget.onTap?.call();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final maxFontSize = width >= 640 ? 46.0 : 40.0;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hoverBg = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : Colors.black.withValues(alpha: 0.03);

    return Semantics(
      button: true,
      selected: widget.isSelected,
      label: widget.value,
      child: Focus(
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: _handleKeyEvent,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: widget.onTap,
            onSecondaryTapDown: (d) =>
                _showContextMenu(context, d.globalPosition),
            onLongPressStart: (d) =>
                _showContextMenu(context, d.globalPosition),
            behavior: HitTestBehavior.opaque,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: _hovered ? hoverBg : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
                border: _focused
                    ? Border.all(
                        color: colorScheme.primary.withValues(alpha: 0.65),
                        width: 1.5,
                      )
                    : null,
              ),
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: maxFontSize,
                    fontWeight: widget.isSelected
                        ? FontWeight.w600
                        : FontWeight.w300,
                    color: colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
