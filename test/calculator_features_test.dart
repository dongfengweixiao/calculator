import 'package:calculator/core/services/calculator_service.dart';
import 'package:calculator/features/calculators/calculator_model.dart';
import 'package:calculator/features/calculators/radix_types.dart';
import 'package:calculator/features/calculators/widgets/history_memory_panel.dart';
import 'package:calculator/features/calculators/widgets/memory_controls.dart';
import 'package:calculator/features/calculators/widgets/operator_panel_row.dart';
import 'package:calculator/features/calculators/widgets/trig_flyout.dart';
import 'package:calculator/features/calculators/word_size_types.dart';
import 'package:calculator/features/date_calculation/date_calculation_engine.dart';
import 'package:calculator/features/unit_converter/widgets/suggested_units.dart';
import 'package:calculator/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapWithApp(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  group('DateCalculationEngine', () {
    test('same dates returns zero', () {
      final d = DateTime(2025, 5, 10);
      final diff = DateCalculationEngine.calculateDifference(d, d);
      expect(diff.isSameDate, isTrue);
      expect(diff.totalDays, 0);
      expect(diff.hasLargerUnits, isFalse);
    });

    test('difference less than a week shows only days', () {
      final diff = DateCalculationEngine.calculateDifference(
        DateTime(2025, 5, 10),
        DateTime(2025, 5, 15),
      );
      expect(diff.totalDays, 5);
      expect(diff.years, 0);
      expect(diff.months, 0);
      expect(diff.weeks, 0);
      expect(diff.days, 5);
      expect(diff.hasLargerUnits, isFalse);
    });

    test('difference is symmetric regardless of date order', () {
      final d1 = DateTime(2023, 1, 15);
      final d2 = DateTime(2025, 4, 29);
      final forward = DateCalculationEngine.calculateDifference(d1, d2);
      final backward = DateCalculationEngine.calculateDifference(d2, d1);
      expect(forward.years, 2);
      expect(forward.months, 3);
      expect(forward.weeks, 2);
      expect(forward.days, 0);
      expect(forward.totalDays, backward.totalDays);
      expect(forward.years, backward.years);
      expect(forward.months, backward.months);
      expect(forward.weeks, backward.weeks);
      expect(forward.days, backward.days);
    });

    test('add/subtract clamps month end like Windows Calculator', () {
      final nonLeap = DateCalculationEngine.addOrSubtract(
        from: DateTime(2025, 1, 31),
        isAdd: true,
        months: 1,
      );
      expect(nonLeap, DateTime(2025, 2, 28));

      final leap = DateCalculationEngine.addOrSubtract(
        from: DateTime(2024, 1, 31),
        isAdd: true,
        months: 1,
      );
      expect(leap, DateTime(2024, 2, 29));

      final sub = DateCalculationEngine.addOrSubtract(
        from: DateTime(2025, 3, 10),
        isAdd: false,
        days: 10,
      );
      expect(sub, DateTime(2025, 2, 28));
    });

    test('out of bounds returns null', () {
      final result = DateCalculationEngine.addOrSubtract(
        from: DateTime(2025, 1, 1),
        isAdd: false,
        years: 900,
      );
      expect(result, isNull);
    });
  });

  group('HistoryMemoryPanel widget', () {
    testWidgets('shows empty states and switches tabs', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          HistoryMemoryPanel(
            historyItems: const [],
            memoryItems: const [],
            showHistoryTab: true,
            onSelectHistory: (_) {},
            onRemoveHistory: (_) {},
            onClearHistory: () {},
            onRecallMemory: (_) {},
            onAddMemory: (_) {},
            onSubtractMemory: (_) {},
            onClearMemoryAt: (_) {},
            onClearAllMemory: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("There's no history yet."), findsOneWidget);

      await tester.tap(find.text('Memory'));
      await tester.pumpAndSettle();

      expect(find.text("There's nothing saved in memory."), findsOneWidget);
    });

    testWidgets('displays history entries and invokes recall callback', (
      tester,
    ) async {
      int? selectedIdx;
      await tester.pumpWidget(
        _wrapWithApp(
          HistoryMemoryPanel(
            historyItems: const [
              CalculatorHistoryEntry(
                engineIndex: 2,
                expression: '12 + 30 =',
                result: '42',
              ),
            ],
            memoryItems: const ['100'],
            showHistoryTab: true,
            onSelectHistory: (i) => selectedIdx = i,
            onRemoveHistory: (_) {},
            onClearHistory: () {},
            onRecallMemory: (_) {},
            onAddMemory: (_) {},
            onSubtractMemory: (_) {},
            onClearMemoryAt: (_) {},
            onClearAllMemory: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('12 + 30 ='), findsOneWidget);
      expect(find.text('42'), findsOneWidget);

      await tester.tap(find.text('42'));
      expect(selectedIdx, 2);
    });

    testWidgets('hides History tab in Programmer mode', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          HistoryMemoryPanel(
            historyItems: const [],
            memoryItems: const ['255'],
            showHistoryTab: false,
            onSelectHistory: (_) {},
            onRemoveHistory: (_) {},
            onClearHistory: () {},
            onRecallMemory: (_) {},
            onAddMemory: (_) {},
            onSubtractMemory: (_) {},
            onClearMemoryAt: (_) {},
            onClearAllMemory: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('History'), findsNothing);
      expect(find.text('Memory'), findsOneWidget);
      expect(find.text('255'), findsOneWidget);
    });
  });

  group('MemoryControls widget', () {
    testWidgets('disables MC/MR/M panel when memory is empty', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          SizedBox(
            height: 40,
            child: MemoryControls(
              hasMemory: false,
              hasError: false,
              showMemoryPanelButton: true,
              onMemoryClear: () {},
              onMemoryRecall: () {},
              onMemoryAdd: () {},
              onMemorySubtract: () {},
              onMemoryStore: () {},
              onMemory: () {},
            ),
          ),
        ),
      );

      final buttons = tester.widgetList<TextButton>(find.byType(TextButton));
      final enabledList = buttons.map((b) => b.onPressed != null).toList();
      // MC=false, MR=false, M+=true, M-=true, MS=true, M▾=false
      expect(enabledList, [false, false, true, true, true, false]);
    });

    testWidgets('hides M panel button when docked', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          SizedBox(
            height: 40,
            child: MemoryControls(
              hasMemory: true,
              hasError: false,
              showMemoryPanelButton: false,
              onMemoryClear: () {},
              onMemoryRecall: () {},
              onMemoryAdd: () {},
              onMemorySubtract: () {},
              onMemoryStore: () {},
              onMemory: () {},
            ),
          ),
        ),
      );

      expect(find.byType(TextButton), findsNWidgets(5));
    });

    testWidgets('evenly distributes all 6 buttons on 320px narrow screen', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          SizedBox(
            width: 320,
            height: 40,
            child: MemoryControls(
              hasMemory: true,
              hasError: false,
              showMemoryPanelButton: true,
              onMemoryClear: () {},
              onMemoryRecall: () {},
              onMemoryAdd: () {},
              onMemorySubtract: () {},
              onMemoryStore: () {},
              onMemory: () {},
            ),
          ),
        ),
      );

      final rects = tester
          .widgetList<TextButton>(find.byType(TextButton))
          .map((w) => tester.getRect(find.byWidget(w)))
          .toList();
      expect(rects.length, 6);
      final gapMcMr = rects[1].left - rects[0].right;
      final gapMsM = rects[5].left - rects[4].right;
      expect(gapMsM, closeTo(gapMcMr, 0.5));
    });
  });

  group('Flyout positioning with top title bar and nested navigator', () {
    testWidgets('Trigonometry flyout opens strictly below trigger button', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Column(
              children: [
                // 模拟 32px 顶部独立窗口标题栏
                const SizedBox(height: 32),
                Expanded(
                  child: Navigator(
                    onGenerateRoute: (_) => MaterialPageRoute<void>(
                      builder: (_) => const Scaffold(
                        body: Padding(
                          padding: EdgeInsets.only(top: 120),
                          child: SizedBox(
                            height: 44,
                            child: OperatorPanelRow(),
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
      );
      await tester.pumpAndSettle();

      final triggerFinder = find.text('Trigonometry');
      final triggerRect = tester.getRect(triggerFinder);

      await tester.tap(triggerFinder);
      await tester.pumpAndSettle();

      final flyoutFinder = find.byType(TrigFlyout);
      expect(flyoutFinder, findsOneWidget);
      final flyoutRect = tester.getRect(flyoutFinder);

      // 弹出面板顶部必须严格在触发按钮底部之下（不遮盖按钮）
      expect(flyoutRect.top, greaterThan(triggerRect.bottom));
    });
  });

  group('SuggestedUnits tight-height layout', () {
    testWidgets('renders whimsical units without overflow at 41.9px height', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const SizedBox(
            width: 289,
            height: 41.9,
            child: SuggestedUnits(
              suggestions: [
                {'value': '4.23', 'unit': 'Metric cups', 'unitId': 1220},
                {'value': '0.01', 'unit': 'Bathtubs', 'unitId': 1221},
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('About equal to'), findsOneWidget);
      expect(find.textContaining('4.23'), findsOneWidget);
    });
  });

  group('CalculatorModel integration with wincalc_engine', () {
    late CalculatorService service;
    late CalculatorModel model;

    setUp(() {
      service = CalculatorService();
      model = CalculatorModel(service: service);
    });

    tearDown(() async {
      await model.dispose();
    });

    test('standard arithmetic records history and supports recall/clear', () {
      model.inputDigit(1);
      model.inputDigit(2);
      model.add();
      model.inputDigit(3);
      model.inputDigit(0);
      model.equals();

      expect(model.display, '42');
      expect(model.historyItems, isNotEmpty);
      expect(model.historyItems.first.result, '42');

      model.clear();
      expect(model.display, '0');

      model.loadHistoryAt(model.historyItems.first.engineIndex);
      expect(model.display, '42');

      model.clearHistory();
      expect(model.historyItems, isEmpty);
    });

    test('multi-slot memory store, add, subtract, recall and clear work', () {
      expect(model.hasMemory, isFalse);

      model.inputDigit(5);
      model.memoryStore();
      expect(model.hasMemory, isTrue);
      expect(model.memoryItems.first, '5');

      model.clear();
      model.inputDigit(3);
      model.memoryAddAt(0);
      expect(model.memoryItems.first, '8');

      model.memorySubtractAt(0);
      expect(model.memoryItems.first, '5');

      model.memoryClear();
      expect(model.hasMemory, isFalse);
      expect(model.memoryItems, isEmpty);
    });

    test('programmer radix, word size and bit flip stay synchronized', () {
      model.setMode(CalculatorMode.programmer);
      model.setWordSize(WordSize.byte);
      expect(model.wordSize, WordSize.byte);

      model.setRadix(RadixType.hex);
      model.inputHex('F');
      model.inputHex('F');
      expect(model.hexValue, 'FF');
      expect(model.decValue, '-1'); // signed 8-bit 0xFF == -1

      model.clear();
      model.toggleBit(0);
      expect(model.decValue, '1');
      model.toggleBit(3);
      expect(model.decValue, '9');
    });

    test('scientific DMS to degrees command uses CMD_DEGREES', () {
      model.setMode(CalculatorMode.scientific);
      // 1.30 in DMS (1 degree 30 minutes) -> 1.5 degrees
      model.inputDigit(1);
      model.inputDecimal();
      model.inputDigit(3);
      model.inputDigit(0);
      model.degreesFromDms();
      expect(model.display, '1.5');
    });
  });
}
