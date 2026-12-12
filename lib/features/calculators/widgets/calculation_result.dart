import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

/// 计算结果显示组件（模仿微软计算器 CalculationResult）
///
/// 右对齐、SemiBold、自动缩放字号避免溢出，支持右键菜单复制/粘贴。
class CalculationResult extends StatelessWidget {
  final VoidCallback? onLeftButton;
  final VoidCallback? onRightButton;
  final VoidCallback? onCopy;
  final VoidCallback? onPaste;
  final bool compact;

  /// 结果文本内容
  final String result;

  const CalculationResult({
    super.key,
    this.onLeftButton,
    this.onRightButton,
    this.onCopy,
    this.onPaste,
    this.compact = false,
    this.result = '0',
  });

  Future<void> _showContextMenu(BuildContext context, Offset globalPos) async {
    if (onCopy == null && onPaste == null) return;
    final l10n = context.l10n;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(globalPos.dx, globalPos.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      items: [
        if (onCopy != null)
          PopupMenuItem<String>(value: 'copy', child: Text(l10n.copy)),
        if (onPaste != null)
          PopupMenuItem<String>(value: 'paste', child: Text(l10n.paste)),
      ],
    );
    if (selected == 'copy') {
      onCopy?.call();
    } else if (selected == 'paste') {
      onPaste?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final maxFontSize = compact
        ? 34.0
        : (screenHeight >= 800 ? 64.0 : 46.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onSecondaryTapDown: (details) =>
          _showContextMenu(context, details.globalPosition),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        child: Align(
          alignment: Alignment.centerRight,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Results(value: result, fontSize: maxFontSize),
          ),
        ),
      ),
    );
  }
}

/// 结果文本组件
class Results extends StatelessWidget {
  final String value;
  final double fontSize;

  const Results({super.key, required this.value, this.fontSize = 46});

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      textAlign: TextAlign.right,
      maxLines: 1,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        height: 1.12,
        letterSpacing: -0.5,
        color: Theme.of(context).colorScheme.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
