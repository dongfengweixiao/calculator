import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../l10n/l10n.dart';
import '../trig_types.dart';
import 'calculator_flyout_helper.dart';
import 'func_flyout.dart';
import 'trig_flyout.dart';

/// 科学计算器操作面板行组件（三角学 ▾ / 函数 ▾）
class OperatorPanelRow extends StatefulWidget {
  final void Function(TrigFunction)? onTrigFunctionSelected;
  final VoidCallback? onAbs;
  final VoidCallback? onFloor;
  final VoidCallback? onCeil;
  final VoidCallback? onRand;
  final VoidCallback? onDms;
  final VoidCallback? onDegrees;
  final bool enabled;

  const OperatorPanelRow({
    super.key,
    this.onTrigFunctionSelected,
    this.onAbs,
    this.onFloor,
    this.onCeil,
    this.onRand,
    this.onDms,
    this.onDegrees,
    this.enabled = true,
  });

  @override
  State<OperatorPanelRow> createState() => _OperatorPanelRowState();
}

class _OperatorPanelRowState extends State<OperatorPanelRow> {
  final GlobalKey _trigKey = GlobalKey();
  final GlobalKey _funcKey = GlobalKey();
  String? _openFlyout;

  Future<void> _showTrigFlyout() async {
    setState(() => _openFlyout = 'trig');
    try {
      await showCalculatorFlyout(
        context: context,
        anchorKey: _trigKey,
        contentWidth: 260,
        contentBuilder: (dialogContext) => TrigFlyout(
          onTrigSelected: (func) {
            Navigator.of(dialogContext).pop();
            widget.onTrigFunctionSelected?.call(func);
          },
        ),
      );
    } finally {
      if (mounted) setState(() => _openFlyout = null);
    }
  }

  Future<void> _showFuncFlyout() async {
    setState(() => _openFlyout = 'func');
    try {
      await showCalculatorFlyout(
        context: context,
        anchorKey: _funcKey,
        contentWidth: 196,
        contentBuilder: (dialogContext) => FuncFlyout(
          onAbs: () {
            Navigator.of(dialogContext).pop();
            widget.onAbs?.call();
          },
          onFloor: () {
            Navigator.of(dialogContext).pop();
            widget.onFloor?.call();
          },
          onCeil: () {
            Navigator.of(dialogContext).pop();
            widget.onCeil?.call();
          },
          onRand: () {
            Navigator.of(dialogContext).pop();
            widget.onRand?.call();
          },
          onDms: () {
            Navigator.of(dialogContext).pop();
            widget.onDms?.call();
          },
          onDegrees: () {
            Navigator.of(dialogContext).pop();
            widget.onDegrees?.call();
          },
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
                key: _trigKey,
                icon: CalculatorIcons.trigButton,
                label: l10n.trigonometry,
                isOpen: _openFlyout == 'trig',
                onPressed: widget.enabled ? _showTrigFlyout : null,
              ),
              const SizedBox(width: 4),
              CalcFlyoutTriggerButton(
                key: _funcKey,
                icon: CalculatorIcons.funcButton,
                label: l10n.function,
                isOpen: _openFlyout == 'func',
                onPressed: widget.enabled ? _showFuncFlyout : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
