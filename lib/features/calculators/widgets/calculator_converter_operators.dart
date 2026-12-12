import 'package:material_ui/material_ui.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';

import 'number_pad.dart';
import 'standard_display_controls.dart';

/// 单位换算操作符组件（5行×3列，与微软计算器 UnitConverter.xaml 一致）
class CalculatorConverterOperators extends StatelessWidget {
  final void Function(int digit)? onDigit;
  final VoidCallback? onDecimal;
  final VoidCallback? onNegate;
  final bool showNegate;
  final VoidCallback? onClear;
  final VoidCallback? onClearEntry;
  final VoidCallback? onBackspace;
  final bool hasEntry;

  const CalculatorConverterOperators({
    super.key,
    this.onDigit,
    this.onDecimal,
    this.onNegate,
    this.showNegate = true,
    this.onClear,
    this.onClearEntry,
    this.onBackspace,
    this.hasEntry = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
      child: LayoutGrid(
        columnSizes: [1.fr, 1.fr, 1.fr],
        rowSizes: [1.fr, 4.fr],
        columnGap: 2,
        rowGap: 2,
        children: [
          const SizedBox.shrink().withGridPlacement(
            columnStart: 0,
            rowStart: 0,
          ),
          // 微软计算器单位换算器首行始终显示 CE 与 ⌫
          ClearEntryButton(
            onPressed: onClearEntry ?? onClear,
          ).withGridPlacement(columnStart: 1, rowStart: 0),
          BackSpaceButton(
            onPressed: onBackspace,
          ).withGridPlacement(columnStart: 2, rowStart: 0),
          NumberPad(
            onDigit: onDigit,
            onDecimal: onDecimal,
            onNegate: onNegate,
            showNegate: showNegate,
          ).withGridPlacement(columnStart: 0, rowStart: 1, columnSpan: 3),
        ],
      ),
    );
  }
}