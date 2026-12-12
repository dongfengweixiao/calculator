import 'package:material_ui/material_ui.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:flutter_it/flutter_it.dart';

import '../../app_config.dart';
import '../../common/view/header_bar.dart';
import '../../core/services/calculator_service.dart';
import '../../core/theme/app_icons.dart';
import '../../l10n/l10n.dart';
import 'calculator_model.dart';
import 'widgets/calculator_standard_operators.dart';
import 'widgets/history_memory_panel.dart';
import 'widgets/row_display_controls.dart';
import 'widgets/row_expression.dart';
import 'widgets/row_memory_controls.dart';
import 'widgets/row_result.dart';
import 'widgets/shared_buttons.dart';

/// 标准计算器页面
class StandardCalculatorPage extends StatefulWidget
    with WatchItStatefulWidgetMixin {
  const StandardCalculatorPage({super.key});

  @override
  State<StandardCalculatorPage> createState() => _StandardCalculatorPageState();
}

class _StandardCalculatorPageState extends State<StandardCalculatorPage> {
  CalculatorModel get _model => di<CalculatorModel>();

  HistoryMemoryTab? _narrowOverlayTab;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _model.setMode(CalculatorMode.standard);
      _model.onToggleHistoryPanel = _toggleNarrowHistory;
    });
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
    final hasError = watchPropertyValue((CalculatorModel m) => m.hasError);
    final hasMemory = watchPropertyValue((CalculatorModel m) => m.hasMemory);
    final isAlwaysOnTop = watchPropertyValue(
      (CalculatorModel m) => m.isAlwaysOnTop,
    );
    // 监听历史与记忆变化以刷新停靠面板
    watchPropertyValue((CalculatorModel m) => m.historyItems);
    watchPropertyValue((CalculatorModel m) => m.memoryItems);

    final size = MediaQuery.sizeOf(context);
    final isDocked = !isAlwaysOnTop && size.width >= kHistoryDockBreakpoint;
    final hideStandardFunctions = isAlwaysOnTop && size.height <= 400;

    return Scaffold(
      body: CalculatorBodyWithDock(
        model: _model,
        showHistoryTab: true,
        isDocked: isDocked,
        hasError: hasError,
        narrowOverlayTab: isAlwaysOnTop ? null : _narrowOverlayTab,
        onDismissOverlay: () => setState(() => _narrowOverlayTab = null),
        mainContent: Column(
          children: [
            if (!isAlwaysOnTop)
              HeaderBar(
                adaptive: true,
                title: Text(l10n.standardMode),
                titleTrailing: AppConfig.windowManagerImplemented
                    ? Tooltip(
                        message: l10n.keepOnTop,
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: TextButton(
                            onPressed: _model.toggleAlwaysOnTop,
                            style: CalcButtonStyles.subtle(context),
                            child: const Icon(
                              CalculatorIcons.keepOnTop,
                              size: 15,
                            ),
                          ),
                        ),
                      )
                    : null,
                actions: [
                  if (!isDocked)
                    Padding(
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
                ],
              ),
            Expanded(
              child: LayoutGrid(
                columnSizes: [1.fr],
                rowSizes: isAlwaysOnTop
                    ? [
                        0.px,
                        72.fr,
                        0.px,
                        0.px,
                        308.fr,
                      ]
                    : [
                        22.fr, // RowExpression
                        72.fr, // RowResult
                        0.px, // RowDisplayControls (标准模式隐藏)
                        32.fr, // RowMemoryControls
                        308.fr, // CalculatorStandardOperators
                      ],
                columnGap: 0,
                rowGap: 0,
                children: [
                  RowExpression(
                    expression: expression,
                  ).withGridPlacement(columnStart: 0, rowStart: 0),
                  RowResult(
                    result: display,
                    compact: isAlwaysOnTop,
                    onCopy: _model.copyToClipboard,
                    onPaste: _model.pasteFromClipboard,
                  ).withGridPlacement(columnStart: 0, rowStart: 1),
                  const RowDisplayControls().withGridPlacement(
                    columnStart: 0,
                    rowStart: 2,
                  ),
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
                  CalculatorStandardOperators(
                    hasError: hasError,
                    hideStandardFunctions: hideStandardFunctions,
                    onPercent: _model.percent,
                    onClearEntry: _model.clearEntry,
                    onClear: _model.clear,
                    onBackspace: _model.backspace,
                    onReciprocal: _model.reciprocal,
                    onSquare: _model.square,
                    onSquareRoot: _model.squareRoot,
                    onDigit: _model.inputDigit,
                    onDecimal: _model.inputDecimal,
                    onNegate: _model.inputNegate,
                    onDivide: _model.divide,
                    onMultiply: _model.multiply,
                    onSubtract: _model.subtract,
                    onAdd: _model.add,
                    onEquals: _model.equals,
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
