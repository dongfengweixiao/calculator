import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../word_size_types.dart';
import 'shared_buttons.dart';
import 'word_size_button.dart';

/// 键盘模式
enum KeypadMode { fullKeypad, bitFlip }

/// 程序员计算器控制栏（全键盘/位切换、字长 QWORD/DWORD/WORD/BYTE、MS、M▾）
class ProgrammerMemoryControls extends StatelessWidget {
  final KeypadMode mode;
  final WordSize wordSize;
  final ValueChanged<KeypadMode>? onModeChanged;
  final ValueChanged<WordSize>? onWordSizeChanged;
  final VoidCallback? onMemoryStore;
  final VoidCallback? onMemory;
  final bool hasMemory;
  final bool hasError;
  final bool showMemoryPanelButton;

  const ProgrammerMemoryControls({
    super.key,
    this.mode = KeypadMode.fullKeypad,
    this.wordSize = WordSize.qword,
    this.onModeChanged,
    this.onWordSizeChanged,
    this.onMemoryStore,
    this.onMemory,
    this.hasMemory = false,
    this.hasError = false,
    this.showMemoryPanelButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 64),
              child: Tooltip(
                message: l10n.fullKeypad,
                child: FullKeypadButton(
                  isSelected: mode == KeypadMode.fullKeypad,
                  onPressed: () => onModeChanged?.call(KeypadMode.fullKeypad),
                ),
              ),
            ),
          ),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 64),
              child: Tooltip(
                message: l10n.bitTogglingKeypad,
                child: BitFlipModeButton(
                  isSelected: mode == KeypadMode.bitFlip,
                  onPressed: () => onModeChanged?.call(KeypadMode.bitFlip),
                ),
              ),
            ),
          ),
          const Spacer(),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 76, maxWidth: 96),
            child: WordSizeButton(
              currentSize: wordSize,
              onChanged: hasError ? null : onWordSizeChanged,
            ),
          ),
          const Spacer(),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 64),
              child: MemStoreButton(
                onPressed: hasError ? null : onMemoryStore,
              ),
            ),
          ),
          if (showMemoryPanelButton)
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 64),
                child: MemoryPanelButton(
                  onPressed: (hasMemory && !hasError) ? onMemory : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
