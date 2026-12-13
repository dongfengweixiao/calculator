import 'package:flutter/services.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/view/create_master_items.dart';
import '../../common/view/header_bar.dart';
import '../../core/config/converter_configs.dart';
import '../../core/services/input/keyboard_handler.dart';
import '../../core/services/input/paste_parser.dart';
import '../calculators/widgets/calculator_converter_operators.dart';
import 'unit_converter_model.dart';
import 'widgets/converter_display.dart';
import 'widgets/suggested_units.dart';
import 'widgets/unit_selector_row.dart';

/// 单位换算页面（模仿微软计算器 UnitConverter.xaml）
///
/// 支持纵屏单列与横屏双列自适应布局、双向切换输入、CE/退格、趣味换算图标、
/// 单位选择持久化及剪贴板/键盘输入。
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
  late UnitConverterModel _model;

  String get _prefsFromKey => 'converter_${widget.type}_unit1';
  String get _prefsToKey => 'converter_${widget.type}_unit2';

  UnitConverterModel _createModel() {
    int? savedUnit1;
    int? savedUnit2;
    if (di.isRegistered<SharedPreferences>()) {
      final sp = di<SharedPreferences>();
      savedUnit1 = sp.getInt(_prefsFromKey);
      savedUnit2 = sp.getInt(_prefsToKey);
    }

    return UnitConverterModel(
      categoryId: widget.config.categoryId,
      allowNegative: widget.config.showSignToggle,
      initialFromUnitId: savedUnit1,
      initialToUnitId: savedUnit2,
      onUnitsPersisted: (u1, u2) {
        if (di.isRegistered<SharedPreferences>()) {
          final sp = di<SharedPreferences>();
          sp.setInt(_prefsFromKey, u1);
          sp.setInt(_prefsToKey, u2);
        }
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _model = UnitConverterSessionStore.obtain(
      key: widget.type,
      create: _createModel,
    );
    KeyboardHandler.attachConverter(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _model.updateLocale(Localizations.localeOf(context));
  }

  @override
  void didUpdateWidget(covariant UnitConverterPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.categoryId != widget.config.categoryId ||
        oldWidget.type != widget.type) {
      _model = UnitConverterSessionStore.obtain(
        key: widget.type,
        create: _createModel,
      );
      _model.updateLocale(Localizations.localeOf(context));
    }
  }

  @override
  void dispose() {
    KeyboardHandler.detachConverter(this);
    super.dispose();
  }

  Future<void> _copyValue(String val) async {
    await Clipboard.setData(
      ClipboardData(text: PasteParser.cleanForCopy(val)),
    );
  }

  Future<void> _pasteIntoActive() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = data?.text?.trim();
    if (raw == null || raw.isEmpty || !mounted) return;
    _model.pasteText(raw);
  }

  // UnitConverterKeyboardDelegate 实现
  @override
  void onConverterDigit(int digit) => _model.inputDigit(digit);

  @override
  void onConverterDecimal() => _model.inputDecimal();

  @override
  void onConverterNegate() => _model.inputNegate();

  @override
  void onConverterClear() => _model.clear();

  @override
  void onConverterBackspace() => _model.backspace();

  @override
  void onConverterCopy() => _copyValue(_model.activeValue);

  @override
  void onConverterPaste() => _pasteIntoActive();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HeaderBar(
        adaptive: true,
        title: Text(localizedConverterTitle(context, widget.type)),
      ),
      body: ListenableBuilder(
        listenable: _model,
        builder: (context, _) {
          final display1 = ConverterDisplay(
            value: _model.value1,
            isSelected: _model.isRow1Selected,
            onTap: () => _model.selectRow(row1: true),
            onCopy: () => _copyValue(_model.value1),
            onPaste: () {
              _model.selectRow(row1: true);
              _pasteIntoActive();
            },
          );

          final unitRow1 = UnitSelectorRow(
            selectedUnit: _model.unit1,
            units: _model.units,
            onUnitChanged: _model.setUnit1,
          );

          final display2 = ConverterDisplay(
            value: _model.value2,
            isSelected: !_model.isRow1Selected,
            onTap: () => _model.selectRow(row1: false),
            onCopy: () => _copyValue(_model.value2),
            onPaste: () {
              _model.selectRow(row1: false);
              _pasteIntoActive();
            },
          );

          final unitRow2 = UnitSelectorRow(
            selectedUnit: _model.unit2,
            units: _model.units,
            onUnitChanged: _model.setUnit2,
          );

          final suggested = SuggestedUnits(suggestions: _model.suggestions);

          final keypad = CalculatorConverterOperators(
            onDigit: _model.inputDigit,
            onDecimal: _model.inputDecimal,
            onNegate: _model.inputNegate,
            onClear: _model.clear,
            onClearEntry: _model.clear,
            onBackspace: _model.backspace,
            showNegate: widget.config.showSignToggle,
          );

          return LayoutBuilder(
            builder: (context, constraints) {
              // 对标微软计算器 UnitConverter.xaml：宽度 >= 高度即切横屏双栏布局
              final isLandscape = constraints.maxWidth >= constraints.maxHeight;

              if (isLandscape) {
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 6),
                          Expanded(flex: 56, child: display1),
                          Expanded(flex: 32, child: unitRow1),
                          const SizedBox(height: 6),
                          Expanded(flex: 56, child: display2),
                          Expanded(flex: 32, child: unitRow2),
                          const Spacer(flex: 16),
                          SizedBox(height: 48, child: suggested),
                          const SizedBox(height: 6),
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
          );
        },
      ),
    );
  }
}
