import 'package:material_ui/material_ui.dart';

import '../word_size_types.dart';
import 'shared_buttons.dart';

/// 位宽文本
String _wordSizeLabel(WordSize size) => switch (size) {
  WordSize.qword => 'QWORD',
  WordSize.dword => 'DWORD',
  WordSize.word => 'WORD',
  WordSize.byte => 'BYTE',
};

/// 位宽切换按钮（由外部 [currentSize] 驱动，避免状态不同步）
///
/// 点击循环切换: QWORD → DWORD → WORD → BYTE → QWORD
class WordSizeButton extends StatelessWidget {
  final WordSize currentSize;
  final ValueChanged<WordSize>? onChanged;

  const WordSizeButton({
    super.key,
    this.currentSize = WordSize.qword,
    this.onChanged,
  });

  void _cycle() {
    final next =
        WordSize.values[(currentSize.index + 1) % WordSize.values.length];
    onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final label = _wordSizeLabel(currentSize);
    return Semantics(
      button: true,
      enabled: onChanged != null,
      label: label,
      child: SizedBox.expand(
        child: TextButton(
          onPressed: onChanged != null ? _cycle : null,
          style: CalcButtonStyles.subtle(context),
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}
