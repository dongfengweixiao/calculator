import 'package:material_ui/material_ui.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';

import '../../../core/theme/app_icons.dart';
import '../trig_types.dart';
import 'shared_buttons.dart';

/// 三角函数弹出面板
///
/// 使用 flutter_layout_grid 实现 2行×4列:
/// ```
///    Col 0      Col 1   Col 2   Col 3
///   ┌──────────┬───────┬───────┬───────┐
///   │  2nd     │  sin  │  cos  │  tan  │
///   ├──────────┼───────┼───────┼───────┤
///   │  Hyp     │  sec  │  csc  │  cot  │
///   └──────────┴───────┴───────┴───────┘
/// ```
class TrigFlyout extends StatefulWidget {
  final void Function(TrigFunction)? onTrigSelected;

  const TrigFlyout({super.key, this.onTrigSelected});

  @override
  State<TrigFlyout> createState() => _TrigFlyoutState();
}

class _TrigFlyoutState extends State<TrigFlyout> {
  bool _isShift = false;
  bool _isHyp = false;

  static const _baseLabels = {
    TrigBase.sin: 'sin',
    TrigBase.cos: 'cos',
    TrigBase.tan: 'tan',
    TrigBase.sec: 'sec',
    TrigBase.csc: 'csc',
    TrigBase.cot: 'cot',
  };

  static const _invLabels = {
    TrigBase.sin: 'sin⁻¹',
    TrigBase.cos: 'cos⁻¹',
    TrigBase.tan: 'tan⁻¹',
    TrigBase.sec: 'sec⁻¹',
    TrigBase.csc: 'csc⁻¹',
    TrigBase.cot: 'cot⁻¹',
  };

  static const _hypLabels = {
    TrigBase.sin: 'sinh',
    TrigBase.cos: 'cosh',
    TrigBase.tan: 'tanh',
    TrigBase.sec: 'sech',
    TrigBase.csc: 'csch',
    TrigBase.cot: 'coth',
  };

  static const _invHypLabels = {
    TrigBase.sin: 'sinh⁻¹',
    TrigBase.cos: 'cosh⁻¹',
    TrigBase.tan: 'tanh⁻¹',
    TrigBase.sec: 'sech⁻¹',
    TrigBase.csc: 'csch⁻¹',
    TrigBase.cot: 'coth⁻¹',
  };

  String _getLabel(TrigBase base) {
    if (_isShift && _isHyp) return _invHypLabels[base]!;
    if (_isShift) return _invLabels[base]!;
    if (_isHyp) return _hypLabels[base]!;
    return _baseLabels[base]!;
  }

  TrigFunction _getFunction(TrigBase base) {
    if (_isShift && _isHyp) {
      return switch (base) {
        TrigBase.sin => TrigFunction.invSinh,
        TrigBase.cos => TrigFunction.invCosh,
        TrigBase.tan => TrigFunction.invTanh,
        TrigBase.sec => TrigFunction.invSech,
        TrigBase.csc => TrigFunction.invCsch,
        TrigBase.cot => TrigFunction.invCoth,
      };
    } else if (_isShift) {
      return switch (base) {
        TrigBase.sin => TrigFunction.invSin,
        TrigBase.cos => TrigFunction.invCos,
        TrigBase.tan => TrigFunction.invTan,
        TrigBase.sec => TrigFunction.invSec,
        TrigBase.csc => TrigFunction.invCsc,
        TrigBase.cot => TrigFunction.invCot,
      };
    } else if (_isHyp) {
      return switch (base) {
        TrigBase.sin => TrigFunction.sinh,
        TrigBase.cos => TrigFunction.cosh,
        TrigBase.tan => TrigFunction.tanh,
        TrigBase.sec => TrigFunction.sech,
        TrigBase.csc => TrigFunction.csch,
        TrigBase.cot => TrigFunction.coth,
      };
    } else {
      return switch (base) {
        TrigBase.sin => TrigFunction.sin,
        TrigBase.cos => TrigFunction.cos,
        TrigBase.tan => TrigFunction.tan,
        TrigBase.sec => TrigFunction.sec,
        TrigBase.csc => TrigFunction.csc,
        TrigBase.cot => TrigFunction.cot,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 96,
      child: LayoutGrid(
        columnSizes: [1.fr, 1.fr, 1.fr, 1.fr],
        rowSizes: [1.fr, 1.fr],
        columnGap: 2,
        rowGap: 2,
        children: [
          // Row 0
          TrigShiftButton(
            isSelected: _isShift,
            onPressed: () => setState(() => _isShift = !_isShift),
          ).withGridPlacement(columnStart: 0, rowStart: 0),
          SinButton(
            label: _getLabel(TrigBase.sin),
            onPressed: () =>
                widget.onTrigSelected?.call(_getFunction(TrigBase.sin)),
          ).withGridPlacement(columnStart: 1, rowStart: 0),
          CosButton(
            label: _getLabel(TrigBase.cos),
            onPressed: () =>
                widget.onTrigSelected?.call(_getFunction(TrigBase.cos)),
          ).withGridPlacement(columnStart: 2, rowStart: 0),
          TanButton(
            label: _getLabel(TrigBase.tan),
            onPressed: () =>
                widget.onTrigSelected?.call(_getFunction(TrigBase.tan)),
          ).withGridPlacement(columnStart: 3, rowStart: 0),
          // Row 1
          HypButton(
            isSelected: _isHyp,
            onPressed: () => setState(() => _isHyp = !_isHyp),
          ).withGridPlacement(columnStart: 0, rowStart: 1),
          SecButton(
            label: _getLabel(TrigBase.sec),
            onPressed: () =>
                widget.onTrigSelected?.call(_getFunction(TrigBase.sec)),
          ).withGridPlacement(columnStart: 1, rowStart: 1),
          CscButton(
            label: _getLabel(TrigBase.csc),
            onPressed: () =>
                widget.onTrigSelected?.call(_getFunction(TrigBase.csc)),
          ).withGridPlacement(columnStart: 2, rowStart: 1),
          CotButton(
            label: _getLabel(TrigBase.cot),
            onPressed: () =>
                widget.onTrigSelected?.call(_getFunction(TrigBase.cot)),
          ).withGridPlacement(columnStart: 3, rowStart: 1),
        ],
      ),
    );
  }
}

/// TrigShift (2nd) 可切换按钮
class TrigShiftButton extends StatelessWidget {
  final bool isSelected;
  final VoidCallback? onPressed;

  const TrigShiftButton({super.key, this.isSelected = false, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CalcButton(
      onPressed: onPressed,
      variant: isSelected
          ? CalcButtonVariant.accent
          : CalcButtonVariant.operator,
      child: const Icon(CalculatorIcons.shift, size: 17),
    );
  }
}

/// Hyp 可切换按钮
class HypButton extends StatelessWidget {
  final bool isSelected;
  final VoidCallback? onPressed;

  const HypButton({super.key, this.isSelected = false, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CalcButton(
      onPressed: onPressed,
      variant: isSelected
          ? CalcButtonVariant.accent
          : CalcButtonVariant.operator,
      child: const Text('hyp', style: TextStyle(fontSize: 13)),
    );
  }
}

class _TrigFunctionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const _TrigFunctionButton({required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CalcButton(
      onPressed: onPressed,
      variant: CalcButtonVariant.operator,
      child: Text(label, style: const TextStyle(fontSize: 13)),
    );
  }
}

/// Sin 按钮族
class SinButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const SinButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) =>
      _TrigFunctionButton(label: label, onPressed: onPressed);
}

/// Cos 按钮族
class CosButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const CosButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) =>
      _TrigFunctionButton(label: label, onPressed: onPressed);
}

/// Tan 按钮族
class TanButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const TanButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) =>
      _TrigFunctionButton(label: label, onPressed: onPressed);
}

/// Sec 按钮族
class SecButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const SecButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) =>
      _TrigFunctionButton(label: label, onPressed: onPressed);
}

/// Csc 按钮族
class CscButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const CscButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) =>
      _TrigFunctionButton(label: label, onPressed: onPressed);
}

/// Cot 按钮族
class CotButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const CotButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) =>
      _TrigFunctionButton(label: label, onPressed: onPressed);
}
