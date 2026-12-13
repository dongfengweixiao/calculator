import 'package:material_ui/material_ui.dart';
import 'package:flutter_it/flutter_it.dart';

import '../../app_config.dart';
import '../../common/view/header_bar.dart';
import '../../core/theme/app_icons.dart';
import '../../l10n/l10n.dart';
import 'calculator_model.dart';
import 'widgets/calculator_standard_operators.dart';
import 'widgets/history_memory_panel.dart';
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
        !_model.isAlwaysOnTop &&
        MediaQuery.sizeOf(context).width >= kHistoryDockBreakpoint;
    if (isDocked || _model.isAlwaysOnTop) return;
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
    // 对标微软计算器 AlwaysOnTop MinWindowHeight="394"：默认 320×394 保留标准函数行，仅小于 394 时折叠
    final hideStandardFunctions = isAlwaysOnTop && size.height < 394;

    final standardOperators = CalculatorStandardOperators(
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
    );

    return Scaffold(
      body: CalculatorBodyWithDock(
        model: _model,
        showHistoryTab: true,
        isDocked: isDocked,
        hasError: hasError,
        narrowOverlayTab: isAlwaysOnTop ? null : _narrowOverlayTab,
        onDismissOverlay: () => setState(() => _narrowOverlayTab = null),
        mainContent: TweenAnimationBuilder<double>(
          // fullViewFactor: 1.0 = 标准完整视图，0.0 = 置顶紧凑迷你视图
          tween: Tween<double>(end: isAlwaysOnTop ? 0.0 : 1.0),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) {
            // 过渡中段加入轻微缩放弹性，强化从标准界面缩放至置顶小界面/返回完整视图的视觉连贯性
            final transitionScale = 1.0 - 0.03 * (4.0 * t * (1.0 - t));

            return Transform.scale(
              scale: transitionScale,
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  if (t > 0.001)
                    ClipRect(
                      child: Align(
                        alignment: Alignment.topCenter,
                        heightFactor: t,
                        child: Opacity(
                          opacity: t.clamp(0.0, 1.0),
                          child: HeaderBar(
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
                              AnimatedSize(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                child: isDocked
                                    ? const SizedBox.shrink()
                                    : Padding(
                                        padding: const EdgeInsets.only(
                                          right: 6,
                                        ),
                                        child: Tooltip(
                                          message: l10n.historyTab,
                                          child: SizedBox(
                                            width: 36,
                                            height: 36,
                                            child: TextButton(
                                              onPressed: _toggleNarrowHistory,
                                              style: CalcButtonStyles.subtle(
                                                context,
                                              ),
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
                        ),
                      ),
                    ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final availHeight = constraints.maxHeight;
                        final totalWeight = 380.0 + 54.0 * t;
                        final exprHeight = t > 0.001
                            ? availHeight * (22.0 * t) / totalWeight
                            : 0.0;
                        final resultHeight = availHeight * 72.0 / totalWeight;
                        final memHeight = t > 0.001
                            ? availHeight * (32.0 * t) / totalWeight
                            : 0.0;
                        final opsHeight =
                            (availHeight -
                                    exprHeight -
                                    resultHeight -
                                    memHeight)
                                .clamp(0.0, availHeight);

                        return Column(
                          children: [
                            if (exprHeight > 0.5)
                              SizedBox(
                                height: exprHeight,
                                child: ClipRect(
                                  child: Opacity(
                                    opacity: t.clamp(0.0, 1.0),
                                    child: RowExpression(
                                      expression: expression,
                                    ),
                                  ),
                                ),
                              ),
                            SizedBox(
                              height: resultHeight,
                              child: RowResult(
                                result: display,
                                compact: isAlwaysOnTop,
                                hasError: hasError,
                                onCopy: _model.copyToClipboard,
                                onPaste: _model.pasteFromClipboard,
                              ),
                            ),
                            if (memHeight > 0.5)
                              SizedBox(
                                height: memHeight,
                                child: ClipRect(
                                  child: Opacity(
                                    opacity: t.clamp(0.0, 1.0),
                                    child: RowMemoryControls(
                                      hasMemory: hasMemory,
                                      hasError: hasError,
                                      showMemoryPanelButton: !isDocked,
                                      onMemoryClear: _model.memoryClear,
                                      onMemoryRecall: _model.memoryRecall,
                                      onMemoryAdd: _model.memoryAdd,
                                      onMemorySubtract: _model.memorySubtract,
                                      onMemoryStore: _model.memoryStore,
                                      onMemory: _toggleNarrowMemory,
                                    ),
                                  ),
                                ),
                              ),
                            SizedBox(
                              height: opsHeight,
                              child: standardOperators,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
