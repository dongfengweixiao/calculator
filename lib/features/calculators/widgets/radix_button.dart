import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/input/paste_parser.dart';
import '../../../l10n/l10n.dart';
import '../radix_types.dart';
import 'shared_buttons.dart';

/// 进制按钮（HEX / DEC / OCT / BIN）
///
/// 左侧 3px 主题色竖条指示选中态，支持右键复制当前进制数值。
class RadixButton extends StatelessWidget {
  final RadixType radix;
  final bool isSelected;
  final String value;
  final VoidCallback? onPressed;

  const RadixButton({
    super.key,
    required this.radix,
    this.isSelected = false,
    this.value = '0',
    this.onPressed,
  });

  String get _label => switch (radix) {
    RadixType.hex => 'HEX',
    RadixType.dec => 'DEC',
    RadixType.oct => 'OCT',
    RadixType.bin => 'BIN',
  };

  Future<void> _showContextMenu(BuildContext context, Offset globalPos) async {
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(globalPos.dx, globalPos.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      items: [PopupMenuItem(value: 'copy', child: Text(context.l10n.copy))],
    );
    if (choice == 'copy') {
      await Clipboard.setData(
        ClipboardData(text: PasteParser.cleanForCopy(value, isProgrammer: true)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isBin = radix == RadixType.bin;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$_label $value',
      child: GestureDetector(
        onSecondaryTapDown: (d) => _showContextMenu(context, d.globalPosition),
      onLongPressStart: (d) => _showContextMenu(context, d.globalPosition),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 26),
          child: SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onPressed,
              style: CalcButtonStyles.subtle(context).copyWith(
                padding: const WidgetStatePropertyAll(
                  EdgeInsets.symmetric(vertical: 4),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(width: 2),
                  // 选中态 3×16px 主题色竖条
                  Container(
                    width: 3,
                    height: 16,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorScheme.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(1.5),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 36,
                    child: Text(
                      _label,
                      style: TextStyle(
                        fontSize: 12,
                        color: isSelected
                            ? colorScheme.onSurface
                            : colorScheme.onSurfaceVariant,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 12,
                        height: isBin ? 1.25 : null,
                        color: isSelected
                            ? colorScheme.onSurface
                            : colorScheme.onSurfaceVariant,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      textAlign: TextAlign.left,
                      softWrap: true,
                      maxLines: isBin ? null : 2,
                      overflow: isBin
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }
}
