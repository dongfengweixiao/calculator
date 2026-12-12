import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../l10n/l10n.dart';
import 'bit_shift_flyout.dart';
import 'bitwise_flyout.dart';
import 'calculator_flyout_helper.dart';

/// 程序员操作面板行组件（按位 ▾ / 位移 ▾）
class ProgrammerOperatorPanelRow extends StatefulWidget {
  final VoidCallback? onAnd;
  final VoidCallback? onOr;
  final VoidCallback? onNot;
  final VoidCallback? onNand;
  final VoidCallback? onNor;
  final VoidCallback? onXor;
  final VoidCallback? onArithmeticShift;
  final VoidCallback? onLogicalShift;
  final VoidCallback? onRotateCircular;
  final VoidCallback? onRotateCarryShift;
  final ShiftType selectedShiftType;
  final bool enabled;

  const ProgrammerOperatorPanelRow({
    super.key,
    this.onAnd,
    this.onOr,
    this.onNot,
    this.onNand,
    this.onNor,
    this.onXor,
    this.onArithmeticShift,
    this.onLogicalShift,
    this.onRotateCircular,
    this.onRotateCarryShift,
    this.selectedShiftType = ShiftType.arithmetic,
    this.enabled = true,
  });

  @override
  State<ProgrammerOperatorPanelRow> createState() =>
      _ProgrammerOperatorPanelRowState();
}

class _ProgrammerOperatorPanelRowState
    extends State<ProgrammerOperatorPanelRow> {
  final GlobalKey _bitwiseKey = GlobalKey();
  final GlobalKey _bitShiftKey = GlobalKey();
  String? _openFlyout;

  Future<void> _showBitwiseFlyout() async {
    setState(() => _openFlyout = 'bitwise');
    try {
      await showCalculatorFlyout(
        context: context,
        anchorKey: _bitwiseKey,
        contentWidth: 210,
        contentBuilder: (dialogContext) => BitwiseFlyout(
          onAnd: () {
            Navigator.of(dialogContext).pop();
            widget.onAnd?.call();
          },
          onOr: () {
            Navigator.of(dialogContext).pop();
            widget.onOr?.call();
          },
          onNot: () {
            Navigator.of(dialogContext).pop();
            widget.onNot?.call();
          },
          onNand: () {
            Navigator.of(dialogContext).pop();
            widget.onNand?.call();
          },
          onNor: () {
            Navigator.of(dialogContext).pop();
            widget.onNor?.call();
          },
          onXor: () {
            Navigator.of(dialogContext).pop();
            widget.onXor?.call();
          },
        ),
      );
    } finally {
      if (mounted) setState(() => _openFlyout = null);
    }
  }

  Future<void> _showBitShiftFlyout() async {
    setState(() => _openFlyout = 'bitShift');
    try {
      await showCalculatorFlyout(
        context: context,
        anchorKey: _bitShiftKey,
        contentWidth: 236,
        estimatedHeight: 190,
        contentBuilder: (dialogContext) => SizedBox(
          width: 236,
          child: BitShiftFlyout(
            onArithmeticShift: () {
              Navigator.of(dialogContext).pop();
              widget.onArithmeticShift?.call();
            },
            onLogicalShift: () {
              Navigator.of(dialogContext).pop();
              widget.onLogicalShift?.call();
            },
            onRotateCircular: () {
              Navigator.of(dialogContext).pop();
              widget.onRotateCircular?.call();
            },
            onRotateCarryShift: () {
              Navigator.of(dialogContext).pop();
              widget.onRotateCarryShift?.call();
            },
            initialSelectedType: widget.selectedShiftType,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _openFlyout = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        const Divider(height: 1),
        Expanded(
          child: Row(
            children: [
              CalcFlyoutTriggerButton(
                key: _bitwiseKey,
                icon: CalculatorIcons.bitwiseButton,
                label: l10n.bitwise,
                isOpen: _openFlyout == 'bitwise',
                onPressed: widget.enabled ? _showBitwiseFlyout : null,
              ),
              const SizedBox(width: 4),
              CalcFlyoutTriggerButton(
                key: _bitShiftKey,
                icon: CalculatorIcons.shiftButton,
                label: l10n.bitShift,
                isOpen: _openFlyout == 'bitShift',
                onPressed: widget.enabled ? _showBitShiftFlyout : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
