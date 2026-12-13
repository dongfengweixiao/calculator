import 'package:material_ui/material_ui.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:flutter_it/flutter_it.dart';

import '../../common/view/header_bar.dart';
import '../../core/theme/app_icons.dart';
import '../../l10n/l10n.dart';
import 'calculator_model.dart';
import 'widgets/calculator_scientific_operators.dart';
import 'widgets/history_memory_panel.dart';
import 'widgets/row_expression.dart';
import 'widgets/row_memory_controls.dart';
import 'widgets/row_result.dart';
import 'widgets/scientific_display_controls.dart';
import 'widgets/shared_buttons.dart';

/// 科学计算器页面
class ScientificCalculatorPage extends StatefulWidget
    with WatchItStatefulWidgetMixin {
  const ScientificCalculatorPage({super.key});

  @override
  State<ScientificCalculatorPage> createState() =>
      _ScientificCalculatorPageState();
}

class _ScientificCalculatorPageState extends State<ScientificCalculatorPage> {
  CalculatorModel get _model => di<CalculatorModel>();

  HistoryMemoryTab? _narrowOverlayTab;

  @override
  void initState() {
    super.initState();
    _model.onToggleHistoryPanel = _toggleNarrowHistory;
  }

  @override
  void dispose() {
    if (_model.onToggleHistoryPanel == _toggleNarrowHistory) {
      _model.onToggleHistoryPanel = null;
    }
    super.dispose();
  }

  void _toggleNarrowHistory() {
    if (!mounted) return;
    final isDocked =
        MediaQuery.sizeOf(context).width >= kHistoryDockBreakpoint;
    if (isDocked) return;
    setState(() {
      _narrowOverlayTab = _narrowOverlayTab == HistoryMemoryTab.history
          ? null
          : HistoryMemoryTab.history;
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
    final angleMode = watchPropertyValue((CalculatorModel m) => m.angleMode);
    final isFtoEActive = watchPropertyValue(
      (CalculatorModel m) => m.isFtoEActive,
    );
    final isFtoEEnabled = watchPropertyValue(
      (CalculatorModel m) => m.isFtoEEnabled,
    );
    final parenCount = watchPropertyValue((CalculatorModel m) => m.parenCount);
    final hasError = watchPropertyValue((CalculatorModel m) => m.hasError);
    final hasMemory = watchPropertyValue((CalculatorModel m) => m.hasMemory);
    final isInputEmpty = watchPropertyValue(
      (CalculatorModel m) => m.isInputEmpty,
    );
    watchPropertyValue((CalculatorModel m) => m.historyItems);
    watchPropertyValue((CalculatorModel m) => m.memoryItems);

    final isDocked = MediaQuery.sizeOf(context).width >= kHistoryDockBreakpoint;

    return Scaffold(
      body: CalculatorBodyWithDock(
        model: _model,
        showHistoryTab: true,
        isDocked: isDocked,
        hasError: hasError,
        narrowOverlayTab: _narrowOverlayTab,
        onDismissOverlay: () => setState(() => _narrowOverlayTab = null),
        mainContent: Column(
          children: [
            HeaderBar(
              title: Text(l10n.scientificMode),
              actions: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: isDocked
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Tooltip(
                            message: l10n.historyTab,
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: TextButton(
                                onPressed: _toggleNarrowHistory,
                                style: CalcButtonStyles.subtle(context),
                                child: const Icon(
                                  CalculatorIcons.history,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
            Expanded(
              child: LayoutGrid(
                columnSizes: [1.fr],
                rowSizes: [
                  22.fr, // RowExpression
                  72.fr, // RowResult
                  32.fr, // ScientificDisplayControls
                  32.fr, // RowMemoryControls
                  276.fr, // CalculatorScientificOperators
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
                  ScientificDisplayControls(
                    angleMode: angleMode,
                    hasError: hasError,
                    onDegree: _model.degrees,
                    onRadian: _model.radian,
                    onGrads: _model.grads,
                    onFtoE: _model.ftoE,
                    isFtoEActive: isFtoEActive,
                    isFtoEEnabled: isFtoEEnabled,
                  ).withGridPlacement(columnStart: 0, rowStart: 2),
                  RowMemoryControls(
                    hasMemory: hasMemory,
                    hasError: hasError,
                    showMemoryPanelButton: !isDocked,
                    onMemoryClear: _model.memoryClear,
                    onMemoryRecall: _model.memoryRecall,
                    onMemoryAdd: _model.memoryAdd,
                    onMemorySubtract: _model.memorySubtract,
                    onMemoryStore: _model.memoryStore,
                    onMemory: _toggleNarrowMemory,
                  ).withGridPlacement(columnStart: 0, rowStart: 3),
                  CalculatorScientificOperators(
                    hasEntry: !isInputEmpty,
                    hasError: hasError,
                    onTrigFunctionSelected: _model.sendTrigFunction,
                    onAbs: _model.abs,
                    onFloor: _model.floor,
                    onCeil: _model.ceil,
                    onRand: _model.rand,
                    onDms: _model.dms,
                    onDegrees: _model.degreesFromDms,
                    onPi: _model.pi,
                    onEuler: _model.euler,
                    onOpenParenthesis: _model.openParen,
                    openParenCount: parenCount,
                    onCloseParenthesis: _model.closeParen,
                    onFactorial: _model.factorial,
                    onInvert: _model.reciprocal,
                    onExp: _model.exp,
                    onMod: _model.mod,
                    onClear: _model.clear,
                    onClearEntry: _model.clearEntry,
                    onBackspace: _model.backspace,
                    onDigit: _model.inputDigit,
                    onDecimal: _model.inputDecimal,
                    onNegate: _model.inputNegate,
                    onDivide: _model.divide,
                    onMultiply: _model.multiply,
                    onSubtract: _model.subtract,
                    onAdd: _model.add,
                    onEquals: _model.equals,
                    onSquare: _model.square,
                    onSquareRoot: _model.squareRoot,
                    onPower: _model.power,
                    onPowerOf10: _model.pow10,
                    onLogBase10: _model.log,
                    onLogBaseE: _model.ln,
                    onCube: _model.cube,
                    onCubeRoot: _model.cubeRoot,
                    onYRoot: _model.yRoot,
                    onPowerOf2: _model.pow2,
                    onLogBaseY: _model.logBaseY,
                    onPowerOfE: _model.powE,
                  ).withGridPlacement(columnStart: 0, rowStart: 4),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
