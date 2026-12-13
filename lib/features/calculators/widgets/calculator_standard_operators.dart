import 'package:material_ui/material_ui.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';

import 'number_pad.dart';
import 'standard_display_controls.dart';
import 'standard_functions.dart';
import 'standard_operators.dart';

/// 标准计算器完整键盘
///
/// 使用 flutter_layout_grid 实现 6行×4列，组合所有子组件:
/// ```
///     Col 0      Col 1      Col 2      Col 3
///    ┌─────────┬─────────┬─────────┬─────────┐
/// R0 │       StandardDisplayControls         │
///    ├─────────┼─────────┼─────────┼─────────┤
/// R1 │      StandardFunctions     │    ÷     │
///    ├─────────┼─────────┼─────────┼─────────┤
/// R2 │                              │    ×     │
/// R3 │          NumberPad           │    −     │
/// R4 │                              │    +     │
/// R5 │                              │    =     │
///    └─────────┴─────────┴─────────┴─────────┘
/// ```
class CalculatorStandardOperators extends StatelessWidget {
  // StandardDisplayControls
  final VoidCallback? onPercent;
  final VoidCallback? onClearEntry;
  final VoidCallback? onClear;
  final VoidCallback? onBackspace;

  // StandardFunctions
  final VoidCallback? onReciprocal;
  final VoidCallback? onSquare;
  final VoidCallback? onSquareRoot;

  // NumberPad
  final void Function(int digit)? onDigit;
  final VoidCallback? onDecimal;
  final VoidCallback? onNegate;

  // StandardOperators
  final VoidCallback? onDivide;
  final VoidCallback? onMultiply;
  final VoidCallback? onSubtract;
  final VoidCallback? onAdd;
  final VoidCallback? onEquals;

  /// 是否处于错误状态（禁用运算符、函数、小数点与正负号）
  final bool hasError;

  /// 紧凑置顶模式（高度不足时隐藏 % 与 1/x, x², √x 行，与微软计算器一致）
  final bool hideStandardFunctions;

  const CalculatorStandardOperators({
    super.key,
    this.onPercent,
    this.onClearEntry,
    this.onClear,
    this.onBackspace,
    this.onReciprocal,
    this.onSquare,
    this.onSquareRoot,
    this.onDigit,
    this.onDecimal,
    this.onNegate,
    this.onDivide,
    this.onMultiply,
    this.onSubtract,
    this.onAdd,
    this.onEquals,
    this.hasError = false,
    this.hideStandardFunctions = false,
  });

  @override
  Widget build(BuildContext context) {
    final opDivide = hasError ? null : onDivide;
    final opMultiply = hasError ? null : onMultiply;
    final opSubtract = hasError ? null : onSubtract;
    final opAdd = hasError ? null : onAdd;
    final opPercent = hasError ? null : onPercent;
    final opReciprocal = hasError ? null : onReciprocal;
    final opSquare = hasError ? null : onSquare;
    final opSquareRoot = hasError ? null : onSquareRoot;
    final opDecimal = hasError ? null : onDecimal;
    final opNegate = hasError ? null : onNegate;

    final Widget grid = hideStandardFunctions
        // 紧凑置顶模式：5行×4列（首行为 CE, C, ⌫, ÷，下方为数字键盘与 ×, −, +, =）
        ? LayoutGrid(
            key: const ValueKey('standard-ops-compact'),
            columnSizes: [1.fr, 1.fr, 1.fr, 1.fr],
            rowSizes: [1.fr, 1.fr, 1.fr, 1.fr, 1.fr],
            columnGap: 2,
            rowGap: 2,
            children: [
              ClearEntryButton(
                onPressed: onClearEntry,
              ).withGridPlacement(columnStart: 0, rowStart: 0),
              ClearButton(
                onPressed: onClear,
              ).withGridPlacement(columnStart: 1, rowStart: 0),
              BackSpaceButton(
                onPressed: onBackspace,
              ).withGridPlacement(columnStart: 2, rowStart: 0),
              NumberPad(
                onDigit: onDigit,
                onDecimal: opDecimal,
                onNegate: opNegate,
              ).withGridPlacement(
                columnStart: 0,
                columnSpan: 3,
                rowStart: 1,
                rowSpan: 4,
              ),
              StandardOperators(
                onDivide: opDivide,
                onMultiply: opMultiply,
                onSubtract: opSubtract,
                onAdd: opAdd,
                onEquals: onEquals,
              ).withGridPlacement(
                columnStart: 3,
                columnSpan: 1,
                rowStart: 0,
                rowSpan: 5,
              ),
            ],
          )
        : LayoutGrid(
            key: const ValueKey('standard-ops-full'),
            columnSizes: [1.fr, 1.fr, 1.fr, 1.fr],
            rowSizes: [1.fr, 1.fr, 1.fr, 1.fr, 1.fr, 1.fr],
            columnGap: 2,
            rowGap: 2,
            children: [
              // Row 0: StandardDisplayControls (spans 4 columns)
              StandardDisplayControls(
                onPercent: opPercent,
                onClearEntry: onClearEntry,
                onClear: onClear,
                onBackspace: onBackspace,
              ).withGridPlacement(
                columnStart: 0,
                columnSpan: 4,
                rowStart: 0,
                rowSpan: 1,
              ),
              // Row 1, Col 0-2: StandardFunctions
              StandardFunctions(
                onReciprocal: opReciprocal,
                onSquare: opSquare,
                onSquareRoot: opSquareRoot,
              ).withGridPlacement(
                columnStart: 0,
                columnSpan: 3,
                rowStart: 1,
                rowSpan: 1,
              ),
              // Row 2-5, Col 0-2: NumberPad
              NumberPad(
                onDigit: onDigit,
                onDecimal: opDecimal,
                onNegate: opNegate,
              ).withGridPlacement(
                columnStart: 0,
                columnSpan: 3,
                rowStart: 2,
                rowSpan: 4,
              ),
              // Row 1-5, Col 3: StandardOperators
              StandardOperators(
                onDivide: opDivide,
                onMultiply: opMultiply,
                onSubtract: opSubtract,
                onAdd: opAdd,
                onEquals: onEquals,
              ).withGridPlacement(
                columnStart: 3,
                columnSpan: 1,
                rowStart: 1,
                rowSpan: 5,
              ),
            ],
          );

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: grid,
      ),
    );
  }
}
