import 'package:material_ui/material_ui.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:flutter_it/flutter_it.dart';

import '../../common/view/header_bar.dart';
import '../../core/services/calculator_service.dart';
import '../../l10n/l10n.dart';
import 'calculator_model.dart';
import 'radix_types.dart';
import 'widgets/calculator_programmer_bit_flip_panel.dart';
import 'widgets/calculator_programmer_operators.dart';
import 'widgets/calculator_programmer_radix_operators.dart';
import 'widgets/history_memory_panel.dart';
import 'widgets/programmer_memory_controls.dart';
import 'widgets/row_expression.dart';
import 'widgets/row_result.dart';

/// 程序员计算器页面
class ProgrammerCalculatorPage extends StatefulWidget
    with WatchItStatefulWidgetMixin {
  const ProgrammerCalculatorPage({super.key});

  @override
  State<ProgrammerCalculatorPage> createState() =>
      _ProgrammerCalculatorPageState();
}

class _ProgrammerCalculatorPageState extends State<ProgrammerCalculatorPage> {
  CalculatorModel get _model => di<CalculatorModel>();

  KeypadMode _keypadMode = KeypadMode.fullKeypad;
  HistoryMemoryTab? _narrowOverlayTab;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _model.setMode(CalculatorMode.programmer);
    });
  }

  void _toggleNarrowMemory() {
    setState(() {
      _narrowOverlayTab = _narrowOverlayTab == HistoryMemoryTab.memory
          ? null
          : HistoryMemoryTab.memory;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final display = watchPropertyValue((CalculatorModel m) => m.display);
    final expression = watchPropertyValue((CalculatorModel m) => m.expression);
    final selectedRadix = watchPropertyValue(
      (CalculatorModel m) => m.selectedRadix,
    );
    final hexValue = watchPropertyValue((CalculatorModel m) => m.hexValue);
    final decValue = watchPropertyValue((CalculatorModel m) => m.decValue);
    final octValue = watchPropertyValue((CalculatorModel m) => m.octValue);
    final binValue = watchPropertyValue((CalculatorModel m) => m.binValue);
    final rawBinary64 = watchPropertyValue(
      (CalculatorModel m) => m.rawBinary64,
    );
    final parenCount = watchPropertyValue((CalculatorModel m) => m.parenCount);
    final wordSize = watchPropertyValue((CalculatorModel m) => m.wordSize);
    final shiftType = watchPropertyValue((CalculatorModel m) => m.shiftType);
    final hasError = watchPropertyValue((CalculatorModel m) => m.hasError);
    final hasMemory = watchPropertyValue((CalculatorModel m) => m.hasMemory);
    final isInputEmpty = watchPropertyValue(
      (CalculatorModel m) => m.isInputEmpty,
    );
    watchPropertyValue((CalculatorModel m) => m.memoryItems);

    final isDocked = MediaQuery.sizeOf(context).width >= kHistoryDockBreakpoint;

    return Scaffold(
      body: CalculatorBodyWithDock(
        model: _model,
        showHistoryTab: false, // 微软计算器程序员模式右侧仅显示记忆标签页
        isDocked: isDocked,
        hasError: hasError,
        allowMemoryMath: false,
        narrowOverlayTab: _narrowOverlayTab,
        onDismissOverlay: () => setState(() => _narrowOverlayTab = null),
        mainContent: Column(
          children: [
            HeaderBar(adaptive: true, title: Text(l10n.programmerMode)),
            Expanded(
              child: LayoutGrid(
                columnSizes: [1.fr],
                rowSizes: [
                  22.fr, // RowExpression
                  72.fr, // RowResult
                  auto, // CalculatorProgrammerOperators（允许 64 位 BIN 完整换行展开）
                  32.fr, // ProgrammerMemoryControls
                  268.fr, // RadixOperators / BitFlipPanel
                ],
                columnGap: 0,
                rowGap: 0,
                children: [
                  RowExpression(
                    expression: expression,
                  ).withGridPlacement(columnStart: 0, rowStart: 0),
                  RowResult(
                    result: display,
                    hasError: hasError,
                    onCopy: _model.copyToClipboard,
                    onPaste: _model.pasteFromClipboard,
                  ).withGridPlacement(columnStart: 0, rowStart: 1),
                  CalculatorProgrammerOperators(
                    selectedRadix: selectedRadix,
                    hexValue: hexValue,
                    decValue: decValue,
                    octValue: octValue,
                    binValue: binValue,
                    onRadixChanged: _model.setRadix,
                  ).withGridPlacement(columnStart: 0, rowStart: 2),
                  ProgrammerMemoryControls(
                    mode: _keypadMode,
                    wordSize: wordSize,
                    hasMemory: hasMemory,
                    hasError: hasError,
                    showMemoryPanelButton: !isDocked,
                    onModeChanged: (mode) {
                      setState(() => _keypadMode = mode);
                    },
                    onWordSizeChanged: _model.setWordSize,
                    onMemoryStore: _model.memoryStore,
                    onMemory: _toggleNarrowMemory,
                  ).withGridPlacement(columnStart: 0, rowStart: 3),
                  (_keypadMode == KeypadMode.fullKeypad
                          ? CalculatorProgrammerRadixOperators(
                              hasEntry: !isInputEmpty,
                              hasError: hasError,
                              shiftType: shiftType,
                              onShiftTypeChanged: _model.setShiftType,
                              onHex: _model.inputHex,
                              isHexEnabled: selectedRadix == RadixType.hex,
                              onDigit: _model.inputDigit,
                              maxDigit: selectedRadix == RadixType.oct
                                  ? 7
                                  : selectedRadix == RadixType.bin
                                  ? 1
                                  : 9,
                              onAnd: _model.and,
                              onOr: _model.or,
                              onNot: _model.not,
                              onNand: _model.nand,
                              onNor: _model.nor,
                              onXor: _model.xor,
                              onOpenParen: _model.openParen,
                              openParenCount: parenCount,
                              onCloseParen: _model.closeParen,
                              onClear: _model.clear,
                              onClearEntry: _model.clearEntry,
                              onBackspace: _model.backspace,
                              result: display,
                              onPercent: _model.mod,
                              onNegate: _model.inputNegate,
                              onDivide: _model.divide,
                              onMultiply: _model.multiply,
                              onSubtract: _model.subtract,
                              onAdd: _model.add,
                              onEquals: _model.equals,
                              onRol: _model.rol,
                              onRor: _model.ror,
                              onLsh: _model.lsh,
                              onRsh: _model.rsh,
                              onRshL: _model.rshl,
                              onRolc: _model.rolc,
                              onRorc: _model.rorc,
                            )
                          : CalculatorProgrammerBitFlipPanel(
                              wordSize: wordSize,
                              binValue: binValue,
                              rawBinary64: rawBinary64,
                              hasError: hasError,
                              onBitToggled: _model.toggleBit,
                            ))
                      .withGridPlacement(columnStart: 0, rowStart: 4),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
