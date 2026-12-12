import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../l10n/l10n.dart';
import '../shift_types.dart';
import 'shared_buttons.dart';

export '../shift_types.dart';

/// 位移弹出面板
class BitShiftFlyout extends StatefulWidget {
  final VoidCallback? onArithmeticShift;
  final VoidCallback? onLogicalShift;
  final VoidCallback? onRotateCircular;
  final VoidCallback? onRotateCarryShift;
  final ShiftType initialSelectedType;

  const BitShiftFlyout({
    super.key,
    this.onArithmeticShift,
    this.onLogicalShift,
    this.onRotateCircular,
    this.onRotateCarryShift,
    this.initialSelectedType = ShiftType.arithmetic,
  });

  @override
  State<BitShiftFlyout> createState() => _BitShiftFlyoutState();
}

class _BitShiftFlyoutState extends State<BitShiftFlyout> {
  late ShiftType _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialSelectedType;
  }

  void _select(ShiftType value) {
    setState(() => _selectedType = value);
    switch (value) {
      case ShiftType.arithmetic:
        widget.onArithmeticShift?.call();
      case ShiftType.logical:
        widget.onLogicalShift?.call();
      case ShiftType.rotate:
        widget.onRotateCircular?.call();
      case ShiftType.rotateCarry:
        widget.onRotateCarryShift?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RadioGroup<ShiftType>(
      groupValue: _selectedType,
      onChanged: (value) {
        if (value != null) _select(value);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RadioListTile<ShiftType>(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(
              l10n.arithmeticShift,
              style: const TextStyle(fontSize: 13),
            ),
            value: ShiftType.arithmetic,
          ),
          RadioListTile<ShiftType>(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(
              l10n.logicalShift,
              style: const TextStyle(fontSize: 13),
            ),
            value: ShiftType.logical,
          ),
          RadioListTile<ShiftType>(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(
              l10n.rotateCircularShift,
              style: const TextStyle(fontSize: 13),
            ),
            value: ShiftType.rotate,
          ),
          RadioListTile<ShiftType>(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(
              l10n.rotateCarryShift,
              style: const TextStyle(fontSize: 13),
            ),
            value: ShiftType.rotateCarry,
          ),
        ],
      ),
    );
  }
}

/// Lsh 算术左移按钮
class LshButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const LshButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${context.l10n.arithmeticShift} (<<)',
      child: CalcButton(
        onPressed: onPressed,
        child: const Icon(CalculatorIcons.rol, size: 17),
      ),
    );
  }
}

/// Rsh 算术右移按钮
class RshButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const RshButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${context.l10n.arithmeticShift} (>>)',
      child: CalcButton(
        onPressed: onPressed,
        child: const Icon(CalculatorIcons.ror, size: 17),
      ),
    );
  }
}

/// LshLogical 逻辑左移按钮
class LshLogicalButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const LshLogicalButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${context.l10n.logicalShift} (Lsh)',
      child: CalcButton(
        onPressed: onPressed,
        child: const Text(
          'Lsh',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

/// RshLogical 逻辑右移按钮
class RshLogicalButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const RshLogicalButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${context.l10n.logicalShift} (Rsh)',
      child: CalcButton(
        onPressed: onPressed,
        child: const Text(
          'Rsh',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

/// RolCarry 带进位旋转左移按钮
class RolCarryButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const RolCarryButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${context.l10n.rotateCarryShift} (RoLC)',
      child: CalcButton(
        onPressed: onPressed,
        child: const Text(
          'RoLC',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

/// RorCarry 带进位旋转右移按钮
class RorCarryButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const RorCarryButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${context.l10n.rotateCarryShift} (RoRC)',
      child: CalcButton(
        onPressed: onPressed,
        child: const Text(
          'RoRC',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
