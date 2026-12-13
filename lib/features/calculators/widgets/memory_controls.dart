import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import 'shared_buttons.dart';

/// 内存控件按钮行（模仿微软计算器 MemoryPanel）
///
/// 窄屏显示 MC / MR / M+ / M- / MS / M▾；
/// 宽屏停靠历史/记忆面板时隐藏 M▾；
/// 记忆为空时自动禁用 MC / MR / M▾，报错时禁用全部记忆按钮。
class MemoryControls extends StatelessWidget {
  final VoidCallback? onMemoryClear;
  final VoidCallback? onMemoryRecall;
  final VoidCallback? onMemoryAdd;
  final VoidCallback? onMemorySubtract;
  final VoidCallback? onMemoryStore;
  final VoidCallback? onMemory;
  final bool hasMemory;
  final bool hasError;
  final bool showMemoryPanelButton;

  const MemoryControls({
    super.key,
    this.onMemoryClear,
    this.onMemoryRecall,
    this.onMemoryAdd,
    this.onMemorySubtract,
    this.onMemoryStore,
    this.onMemory,
    this.hasMemory = false,
    this.hasError = false,
    this.showMemoryPanelButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final canRecallOrClear = hasMemory && !hasError;
    final canStoreOrMutate = !hasError;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const maxSlotWidth = 80.0;
          final count = showMemoryPanelButton ? 6 : 5;
          final slotWidth = (constraints.maxWidth / count).clamp(
            0.0,
            maxSlotWidth,
          );
          final hasExtraSpace = constraints.maxWidth > count * maxSlotWidth;

          Widget buildSlot(Widget child) => SizedBox(
            width: slotWidth,
            height: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: child,
            ),
          );

          return Row(
            children: [
              buildSlot(
                ClearMemoryButton(
                  onPressed: canRecallOrClear ? onMemoryClear : null,
                ),
              ),
              buildSlot(
                MemRecallButton(
                  onPressed: canRecallOrClear ? onMemoryRecall : null,
                ),
              ),
              buildSlot(
                MemPlusButton(
                  onPressed: canStoreOrMutate ? onMemoryAdd : null,
                ),
              ),
              buildSlot(
                MemMinusButton(
                  onPressed: canStoreOrMutate ? onMemorySubtract : null,
                ),
              ),
              buildSlot(
                MemButton(
                  onPressed: canStoreOrMutate ? onMemoryStore : null,
                ),
              ),
              if (showMemoryPanelButton) ...[
                if (hasExtraSpace) const Spacer(),
                buildSlot(
                  MemoryButton(
                    onPressed: canRecallOrClear ? onMemory : null,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// MC 清除内存按钮
class ClearMemoryButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const ClearMemoryButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'MC',
      child: Tooltip(
        message: 'MC',
        child: SizedBox.expand(
          child: TextButton(
            onPressed: onPressed,
            style: CalcButtonStyles.subtle(context),
            child: const Icon(CalculatorIcons.memoryClear, size: 14),
          ),
        ),
      ),
    );
  }
}

/// MR 内存召回按钮
class MemRecallButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const MemRecallButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'MR',
      child: Tooltip(
        message: 'MR',
        child: SizedBox.expand(
          child: TextButton(
            onPressed: onPressed,
            style: CalcButtonStyles.subtle(context),
            child: const Icon(CalculatorIcons.memoryRecall, size: 14),
          ),
        ),
      ),
    );
  }
}

/// M+ 内存加按钮
class MemPlusButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const MemPlusButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'M+',
      child: Tooltip(
        message: 'M+',
        child: SizedBox.expand(
          child: TextButton(
            onPressed: onPressed,
            style: CalcButtonStyles.subtle(context),
            child: const Icon(CalculatorIcons.memoryAdd, size: 14),
          ),
        ),
      ),
    );
  }
}

/// M- 内存减按钮
class MemMinusButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const MemMinusButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'M-',
      child: Tooltip(
        message: 'M-',
        child: SizedBox.expand(
          child: TextButton(
            onPressed: onPressed,
            style: CalcButtonStyles.subtle(context),
            child: const Icon(CalculatorIcons.memorySubtract, size: 14),
          ),
        ),
      ),
    );
  }
}

/// MS 内存存储按钮
class MemButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const MemButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'MS',
      child: Tooltip(
        message: 'MS',
        child: SizedBox.expand(
          child: TextButton(
            onPressed: onPressed,
            style: CalcButtonStyles.subtle(context),
            child: const Icon(CalculatorIcons.memoryStore, size: 14),
          ),
        ),
      ),
    );
  }
}

/// M▾ 内存面板按钮
class MemoryButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const MemoryButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'M',
      child: Tooltip(
        message: 'M',
        child: SizedBox.expand(
          child: TextButton(
            onPressed: onPressed,
            style: CalcButtonStyles.subtle(context),
            child: const Icon(CalculatorIcons.showMemoryPanel, size: 14),
          ),
        ),
      ),
    );
  }
}
