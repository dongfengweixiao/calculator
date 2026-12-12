import 'package:material_ui/material_ui.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';

import '../../../l10n/l10n.dart';
import 'shared_buttons.dart';
import 'hex_digit_pad.dart';
import 'number_pad.dart';
import 'programmer_operator_panel_row.dart';
import 'clear_backspace_row.dart';
import 'standard_operators.dart';
import 'bit_shift_flyout.dart';

/// 程序员计算器基数键盘面板
///
/// 使用 flutter_layout_grid 实现 7行×5列:
/// ```
///    Col 0      Col 1      Col 2      Col 3      Col 4
///   ┌─────────────────────────────────────────────────┐
///   │        ProgrammerOperatorPanelRow (占5列)         │ Row 0
///   ├──────────┼──────────┼──────────┼──────────┼─────┤
///   │          │   Rol    │   Ror    │   Rlc    │     │ Row 1
///   ├──────────┼──────────┼──────────┼──────────┼─────┤
///   │          │    (     │    )     │    %     │  ÷  │ Row 2
///   ├──────────┼──────────┴──────────┴──────────┼─────┤
///   │          │                                │  ×  │ Row 3
///   ├──────────┤       NumberPad (4行×3列)       ├─────┤ Row 4
///   │          │                                │  −  │ Row 5
///   ├──────────┼──────────┬──────────┬──────────┼─────┤ Row 6
///   │          │          │          │          │  =  │
///   └──────────┴──────────┴──────────┴──────────┴─────┘
/// ```
class CalculatorProgrammerRadixOperators extends StatefulWidget {
  final VoidCallback? onAnd;
  final VoidCallback? onOr;
  final VoidCallback? onNot;
  final VoidCallback? onNand;
  final VoidCallback? onNor;
  final VoidCallback? onXor;
  final VoidCallback? onBitShift;

  final VoidCallback? onRol;
  final VoidCallback? onRor;
  final VoidCallback? onClear;
  final VoidCallback? onClearEntry;
  final VoidCallback? onBackspace;
  final VoidCallback? onRlc;
  final String result;
  final VoidCallback? onOpenParen;
  final VoidCallback? onCloseParen;
  final VoidCallback? onPercent;
  final int openParenCount;

  final void Function(String hex)? onHex;

  final void Function(int digit)? onDigit;
  final VoidCallback? onDecimal;
  final VoidCallback? onNegate;

  final VoidCallback? onDivide;
  final VoidCallback? onMultiply;
  final VoidCallback? onSubtract;
  final VoidCallback? onAdd;
  final VoidCallback? onEquals;

  final VoidCallback? onLsh;
  final VoidCallback? onRsh;
  final VoidCallback? onRshL;
  final VoidCallback? onRolc;
  final VoidCallback? onRorc;

  /// 十六进制按钮是否可用
  final bool isHexEnabled;

  /// 最大可用数字，超过此值的数字按钮将被禁用
  final int maxDigit;

  final bool hasEntry;
  final bool hasError;
  final ShiftType? shiftType;
  final ValueChanged<ShiftType>? onShiftTypeChanged;

  const CalculatorProgrammerRadixOperators({
    super.key,
    this.onAnd,
    this.onOr,
    this.onNot,
    this.onNand,
    this.onNor,
    this.onXor,
    this.onBitShift,
    this.onRol,
    this.onRor,
    this.onClear,
    this.onClearEntry,
    this.onBackspace,
    this.onRlc,
    this.result = '0',
    this.onOpenParen,
    this.onCloseParen,
    this.openParenCount = 0,
    this.onPercent,
    this.onHex,
    this.onDigit,
    this.onDecimal,
    this.onNegate,
    this.onDivide,
    this.onMultiply,
    this.onSubtract,
    this.onAdd,
    this.onEquals,
    this.onLsh,
    this.onRsh,
    this.onRshL,
    this.onRolc,
    this.onRorc,
    this.isHexEnabled = true,
    this.maxDigit = 9,
    this.hasEntry = false,
    this.hasError = false,
    this.shiftType,
    this.onShiftTypeChanged,
  });

  @override
  State<CalculatorProgrammerRadixOperators> createState() =>
      _CalculatorProgrammerRadixOperatorsState();
}

class _CalculatorProgrammerRadixOperatorsState
    extends State<CalculatorProgrammerRadixOperators> {
  // 位移类型（未外部受控时作为本地后备状态）
  ShiftType _localShiftType = ShiftType.arithmetic;

  ShiftType get _effectiveShiftType => widget.shiftType ?? _localShiftType;

  void _setShiftType(ShiftType type) {
    if (widget.onShiftTypeChanged != null) {
      widget.onShiftTypeChanged!(type);
    } else {
      setState(() => _localShiftType = type);
    }
  }

  VoidCallback? _guard(VoidCallback? fn) => widget.hasError ? null : fn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
      child: LayoutGrid(
        columnSizes: [1.fr, 1.fr, 1.fr, 1.fr, 1.fr],
        rowSizes: [1.fr, 1.fr, 1.fr, 1.fr, 1.fr, 1.fr, 1.fr],
        columnGap: 2,
        rowGap: 2,
        children: [
          // Row 0: ProgrammerOperatorPanelRow (占5列)
          ProgrammerOperatorPanelRow(
            enabled: !widget.hasError,
            onAnd: widget.onAnd,
            onOr: widget.onOr,
            onNot: widget.onNot,
            onNand: widget.onNand,
            onNor: widget.onNor,
            onXor: widget.onXor,
            onArithmeticShift: () => _setShiftType(ShiftType.arithmetic),
            onLogicalShift: () => _setShiftType(ShiftType.logical),
            onRotateCircular: () => _setShiftType(ShiftType.rotate),
            onRotateCarryShift: () => _setShiftType(ShiftType.rotateCarry),
            selectedShiftType: _effectiveShiftType,
          ).withGridPlacement(columnStart: 0, rowStart: 0, columnSpan: 5),
          // Row 1
          _buildLeftShiftButton().withGridPlacement(columnStart: 1, rowStart: 1),
          _buildRightShiftButton().withGridPlacement(
            columnStart: 2,
            rowStart: 1,
          ),
          ClearBackspaceRow(
            hasEntry: widget.hasEntry,
            onClear: widget.onClear,
            onClearEntry: widget.onClearEntry,
            onBackspace: widget.onBackspace,
          ).withGridPlacement(columnStart: 3, columnSpan: 2, rowStart: 1),
          // Row 2
          OpenParenthesisButton(
            onPressed: _guard(widget.onOpenParen),
            count: widget.openParenCount,
          ).withGridPlacement(columnStart: 1, rowStart: 2),
          CloseParenthesisButton(
            onPressed: _guard(widget.onCloseParen),
          ).withGridPlacement(columnStart: 2, rowStart: 2),
          PercentButton(
            onPressed: _guard(widget.onPercent),
          ).withGridPlacement(columnStart: 3, rowStart: 2),
          // Row 2~6, Col 4: StandardOperators
          StandardOperators(
            onDivide: _guard(widget.onDivide),
            onMultiply: _guard(widget.onMultiply),
            onSubtract: _guard(widget.onSubtract),
            onAdd: _guard(widget.onAdd),
            onEquals: widget.onEquals,
          ).withGridPlacement(columnStart: 4, rowStart: 2, rowSpan: 5),
          // Row 1~6, Col 0: HexDigitPad (错误态下 HEX 模式下 A-F 与 0-9 一样保持可用以恢复输入)
          HexDigitPad(
            onHex: widget.onHex,
            isEnabled: widget.isHexEnabled,
          ).withGridPlacement(columnStart: 0, rowStart: 1, rowSpan: 6),
          // Row 3~6, Col 1~3: NumberPad
          NumberPad(
            onDigit: widget.onDigit,
            onDecimal: null, // 程序员模式小数点始终禁用
            onNegate: _guard(widget.onNegate),
            maxDigit: widget.maxDigit,
          ).withGridPlacement(
            columnStart: 1,
            rowStart: 3,
            columnSpan: 3,
            rowSpan: 4,
          ),
        ],
      ),
    );
  }

  // 根据位移类型构建左移按钮
  Widget _buildLeftShiftButton() {
    switch (_effectiveShiftType) {
      case ShiftType.arithmetic:
        return LshButton(onPressed: _guard(widget.onLsh));
      case ShiftType.logical:
        return LshLogicalButton(onPressed: _guard(widget.onLsh));
      case ShiftType.rotate:
        return RolButton(onPressed: _guard(widget.onRol));
      case ShiftType.rotateCarry:
        return RolCarryButton(onPressed: _guard(widget.onRolc));
    }
  }

  // 根据位移类型构建右移按钮
  Widget _buildRightShiftButton() {
    switch (_effectiveShiftType) {
      case ShiftType.arithmetic:
        return RshButton(onPressed: _guard(widget.onRsh));
      case ShiftType.logical:
        return RshLogicalButton(onPressed: _guard(widget.onRshL));
      case ShiftType.rotate:
        return RorButton(onPressed: _guard(widget.onRor));
      case ShiftType.rotateCarry:
        return RorCarryButton(onPressed: _guard(widget.onRorc));
    }
  }
}

/// Rol 旋转左移按钮
class RolButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const RolButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${context.l10n.rotateCircularShift} (RoL)',
      child: CalcButton(
        onPressed: onPressed,
        child: const Text(
          'RoL',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

/// Ror 旋转右移按钮
class RorButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const RorButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${context.l10n.rotateCircularShift} (RoR)',
      child: CalcButton(
        onPressed: onPressed,
        child: const Text(
          'RoR',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
