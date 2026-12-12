import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:wincalc_engine/wincalc_engine.dart';

import '../../app/view/create_master_items.dart';
import '../../common/view/header_bar.dart';
import '../../core/config/converter_configs.dart';
import '../../core/services/input/keyboard_handler.dart';
import '../../core/services/unit_converter_service.dart';
import '../calculators/widgets/calculator_converter_operators.dart';
import 'widgets/converter_display.dart';
import 'widgets/suggested_units.dart';
import 'widgets/unit_selector_row.dart';

/// 单位换算页面（模仿微软计算器 UnitConverter.xaml）
///
/// 支持纵屏单列与横屏双列自适应布局、双向切换输入、CE/退格、趣味换算图标及剪贴板/键盘输入。
class UnitConverterPage extends StatefulWidget {
  final UnitConverterConfig config;
  final String type;

  const UnitConverterPage({
    super.key,
    required this.config,
    required this.type,
  });

  @override
  State<UnitConverterPage> createState() => _UnitConverterPageState();
}

class _UnitConverterPageState extends State<UnitConverterPage>
    implements UnitConverterKeyboardDelegate {
  final _service = UnitConverterService();

  /// 当前选中的是 RowDisplay1（true）还是 RowDisplay2（false）
  bool _isFromSelected = true;

  /// 引擎方向是否已反转（from/to 是否已交换）
  bool _engineIsReversed = false;

  @override
  void initState() {
    super.initState();
    _service.initialize(categoryId: widget.config.categoryId);
    KeyboardHandler.activeConverterDelegate = this;
  }

  @override
  void dispose() {
    if (KeyboardHandler.activeConverterDelegate == this) {
      KeyboardHandler.activeConverterDelegate = null;
    }
    _service.dispose();
    super.dispose();
  }

  /// 将引擎的 from/to 方向同步为当前选中状态
  void _syncEngine() {
    final shouldReverse = !_isFromSelected;
    if (shouldReverse != _engineIsReversed) {
      _service.switchActive(_service.getFromValue());
      _engineIsReversed = shouldReverse;
    }
  }

  void _handleDigit(int digit) {
    setState(() {
      _syncEngine();
      _service.sendDigit(digit);
    });
  }

  void _handleDecimal() {
    setState(() {
      _syncEngine();
      _service.sendDecimal();
    });
  }

  void _handleNegate() {
    if (!widget.config.showSignToggle) return;
    setState(() {
      _syncEngine();
      _service.sendNegate();
    });
  }

  void _handleClear() {
    setState(() {
      _syncEngine();
      _service.sendClear();
    });
  }

  void _handleBackspace() {
    setState(() {
      _syncEngine();
      _service.sendBackspace();
    });
  }

  Future<void> _copyValue(String val) async {
    await Clipboard.setData(ClipboardData(text: val));
  }

  Future<void> _pasteIntoActive() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = data?.text?.trim();
    if (raw == null || raw.isEmpty || !mounted) return;
    setState(() {
      _syncEngine();
      _service.pasteText(raw, allowNegative: widget.config.showSignToggle);
    });
  }

  String get _activeDisplayValue {
    if (_isFromSelected) {
      return _engineIsReversed
          ? _service.getToValue()
          : _service.getFromValue();
    }
    return _engineIsReversed
        ? _service.getFromValue()
        : _service.getToValue();
  }

  // UnitConverterKeyboardDelegate 实现
  @override
  void onConverterDigit(int digit) => _handleDigit(digit);

  @override
  void onConverterDecimal() => _handleDecimal();

  @override
  void onConverterNegate() => _handleNegate();

  @override
  void onConverterClear() => _handleClear();

  @override
  void onConverterBackspace() => _handleBackspace();

  @override
  void onConverterCopy() => _copyValue(_activeDisplayValue);

  @override
  void onConverterPaste() => _pasteIntoActive();

  @override
  Widget build(BuildContext context) {
    final l10n = WincalcLocalizations.of(context);
    _service.setLocale(l10n);

    final category = _service.currentCategory;
    final units = category?.units ?? [];

    final value1 = _engineIsReversed
        ? _service.getToValue()
        : _service.getFromValue();
    final value2 = _engineIsReversed
        ? _service.getFromValue()
        : _service.getToValue();

    final display1 = ConverterDisplay(
      value: value1,
      isSelected: _isFromSelected,
      onTap: () => setState(() => _isFromSelected = true),
      onCopy: () => _copyValue(value1),
      onPaste: () {
        setState(() => _isFromSelected = true);
        _pasteIntoActive();
      },
    );

    final unitRow1 = UnitSelectorRow(
      selectedUnit: _engineIsReversed ? _service.toUnit : _service.fromUnit,
      units: units,
      onUnitChanged: (unit) {
        setState(() {
          if (!_engineIsReversed) {
            _service.setUnits(
              fromUnitId: unit.id,
              toUnitId: _service.toUnit?.id ?? unit.id,
            );
          } else {
            _service.setUnits(
              fromUnitId: _service.fromUnit?.id ?? unit.id,
              toUnitId: unit.id,
            );
          }
        });
      },
    );

    final display2 = ConverterDisplay(
      value: value2,
      isSelected: !_isFromSelected,
      onTap: () => setState(() => _isFromSelected = false),
      onCopy: () => _copyValue(value2),
      onPaste: () {
        setState(() => _isFromSelected = false);
        _pasteIntoActive();
      },
    );

    final unitRow2 = UnitSelectorRow(
      selectedUnit: _engineIsReversed ? _service.fromUnit : _service.toUnit,
      units: units,
      onUnitChanged: (unit) {
        setState(() {
          if (!_engineIsReversed) {
            _service.setUnits(
              fromUnitId: _service.fromUnit?.id ?? unit.id,
              toUnitId: unit.id,
            );
          } else {
            _service.setUnits(
              fromUnitId: unit.id,
              toUnitId: _service.toUnit?.id ?? unit.id,
            );
          }
        });
      },
    );

    final suggested = SuggestedUnits(
      suggestions: _service.getSuggestedValues(),
    );

    final keypad = CalculatorConverterOperators(
      onDigit: _handleDigit,
      onDecimal: _handleDecimal,
      onNegate: _handleNegate,
      onClear: _handleClear,
      onClearEntry: _handleClear,
      onBackspace: _handleBackspace,
      showNegate: widget.config.showSignToggle,
    );

    return Scaffold(
      appBar: HeaderBar(
        adaptive: true,
        title: Text(localizedConverterTitle(context, widget.type)),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLandscape =
              constraints.maxWidth >= constraints.maxHeight &&
              constraints.maxWidth >= 600;

          if (isLandscape) {
            return Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      Expanded(flex: 56, child: display1),
                      Expanded(flex: 32, child: unitRow1),
                      const SizedBox(height: 8),
                      Expanded(flex: 56, child: display2),
                      Expanded(flex: 32, child: unitRow2),
                      const Spacer(flex: 24),
                      SizedBox(height: 52, child: suggested),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                Expanded(child: keypad),
              ],
            );
          }

          return LayoutGrid(
            columnSizes: [1.fr],
            rowSizes: [
              56.fr, // RowDisplay1
              32.fr, // RowUnit1
              56.fr, // RowDisplay2
              32.fr, // RowUnit2
              48.px, // RowDltrUnits (对标原版 MinHeight="48")
              272.fr, // RowNumPad
            ],
            columnGap: 0,
            rowGap: 0,
            children: [
              display1.withGridPlacement(columnStart: 0, rowStart: 0),
              unitRow1.withGridPlacement(columnStart: 0, rowStart: 1),
              display2.withGridPlacement(columnStart: 0, rowStart: 2),
              unitRow2.withGridPlacement(columnStart: 0, rowStart: 3),
              suggested.withGridPlacement(columnStart: 0, rowStart: 4),
              keypad.withGridPlacement(columnStart: 0, rowStart: 5),
            ],
          );
        },
      ),
    );
  }
}
