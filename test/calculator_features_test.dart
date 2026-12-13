import 'package:calculator/app/android_platform_bridge.dart';
import 'package:calculator/app/app_model.dart';
import 'package:calculator/app/native_window_helper.dart';
import 'package:calculator/app/view/app_title_bar.dart';
import 'package:calculator/app/view/desktop_home_page.dart';
import 'package:calculator/app/view/routing_manager.dart';
import 'package:calculator/common/page_ids.dart';
import 'package:calculator/common/view/theme.dart';
import 'package:calculator/common/view/ui_constants.dart';
import 'package:calculator/core/services/calculator_service.dart';
import 'package:calculator/core/services/input/keyboard_handler.dart';
import 'package:calculator/core/services/input/paste_parser.dart';
import 'package:calculator/core/services/unit_converter_service.dart';
import 'package:calculator/features/calculators/calculator_model.dart';
import 'package:calculator/features/calculators/radix_types.dart';
import 'package:calculator/features/calculators/shift_types.dart';
import 'package:calculator/features/calculators/standard_calculator_page.dart';
import 'package:calculator/features/calculators/widgets/calculation_result.dart';
import 'package:calculator/features/calculators/widgets/calculator_programmer_bit_flip_panel.dart';
import 'package:calculator/features/calculators/widgets/history_memory_panel.dart';
import 'package:calculator/features/calculators/widgets/memory_controls.dart';
import 'package:calculator/features/calculators/widgets/operator_panel_row.dart';
import 'package:calculator/features/calculators/widgets/radix_button.dart';
import 'package:calculator/features/calculators/widgets/shared_buttons.dart';
import 'package:calculator/features/calculators/widgets/trig_flyout.dart';
import 'package:calculator/features/calculators/word_size_types.dart';
import 'package:calculator/features/date_calculation/date_calculation_engine.dart';
import 'package:calculator/features/date_calculation/date_calculation_model.dart';
import 'package:calculator/features/date_calculation/date_calculation_page.dart';
import 'package:calculator/features/unit_converter/unit_converter_model.dart';
import 'package:calculator/features/unit_converter/widgets/suggested_units.dart';
import 'package:calculator/l10n/app_localizations.dart';
import 'package:calculator/settings/app_preferences.dart';
import 'package:calculator/settings/settings_model.dart';
import 'package:calculator/settings/settings_service.dart';
import 'package:calculator/settings/view/theme_section.dart';
import 'package:calculator/settings/view/theme_tile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_it/flutter_it.dart';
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

    test('subtract applies days before months like Windows Calculator', () {
      // 2024-03-31 - 1 day = 2024-03-30; - 1 month = 2024-02-29 (leap year)
      final result = DateCalculationEngine.addOrSubtract(
        from: DateTime(2024, 3, 31),
        isAdd: false,
        months: 1,
        days: 1,
      );
      expect(result, DateTime(2024, 2, 29));
    });

    test('leap-year add and difference match Windows Calculator DateCalculator', () {
      // 2024-02-29 + 1 year = 2025-02-28; + 1 month = 2025-03-28
      final added = DateCalculationEngine.addOrSubtract(
        from: DateTime(2024, 2, 29),
        isAdd: true,
        years: 1,
        months: 1,
      );
      expect(added, DateTime(2025, 3, 28));

      // 2024-02-29 -> 2025-03-29: 1 year, 1 month, 1 day
      final diff = DateCalculationEngine.calculateDifference(
        DateTime(2024, 2, 29),
        DateTime(2025, 3, 29),
      );
      expect(diff.years, 1);
      expect(diff.months, 1);
      expect(diff.weeks, 0);
      expect(diff.days, 1);
      expect(diff.totalDays, 394);
    });

    test('DateCalculationModel syncs start date across sub-modes', () {
      final dateModel = DateCalculationModel(
        initialDate: DateTime(2025, 6, 15),
      );
      dateModel.setDiffFrom(DateTime(2024, 2, 29));
      dateModel.setMode(DateCalcMode.addSubtract);
      expect(dateModel.offsetFrom, DateTime(2024, 2, 29));

      dateModel.setOffsetFrom(DateTime(2026, 1, 10));
      dateModel.setMode(DateCalcMode.difference);
      expect(dateModel.diffFrom, DateTime(2026, 1, 10));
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

    test('programmer BIN mode preserves error text on divide by zero', () {
      model.setMode(CalculatorMode.programmer);
      model.setRadix(RadixType.bin);
      model.inputDigit(1);
      model.divide();
      model.inputDigit(0);
      model.equals();

      expect(model.hasError, isTrue);
      expect(model.display.toLowerCase(), contains('zero'));
      expect(CalculatorModel.formatBinary(''), '0');
    });

    test('programmer shiftType persists and dispatches shiftLeft/shiftRight', () {
      model.setMode(CalculatorMode.programmer);
      model.setWordSize(WordSize.byte);
      model.setRadix(RadixType.dec);

      model.setShiftType(ShiftType.rotate);
      expect(model.shiftType, ShiftType.rotate);

      // 0b1000_0000 (-128 in signed byte) rotated left by 1 -> 0b0000_0001 (1)
      model.toggleBit(7);
      model.shiftLeft();
      expect(model.decValue, '1');

      // Rotate right by 1 -> back to bit 7 (-128)
      model.shiftRight();
      expect(model.decValue, '-128');
    });

    test('scientific F-E resets on clear and mode switch and disables on history load', () {
      model.setMode(CalculatorMode.scientific);
      expect(model.isFtoEActive, isFalse);

      // Toggle F-E on with a value, then clear: engine m_nFE must also reset
      model.inputDigit(1);
      model.inputDigit(2);
      model.ftoE();
      expect(model.isFtoEActive, isTrue);
      expect(model.display.toLowerCase(), contains('e'));

      model.clear();
      expect(model.isFtoEActive, isFalse);

      // Re-entering 12 must NOT still be formatted in scientific notation
      model.inputDigit(1);
      model.inputDigit(2);
      expect(model.display, '12');

      // History load disables F-E until next input
      model.add();
      model.inputDigit(3);
      model.equals();
      expect(model.historyItems, isNotEmpty);
      model.loadHistoryAt(model.historyItems.first.engineIndex);
      expect(model.isFtoEEnabled, isFalse);
      model.inputDigit(5);
      expect(model.isFtoEEnabled, isTrue);

      model.ftoE();
      expect(model.isFtoEActive, isTrue);
      model.setMode(CalculatorMode.standard);
      expect(model.isFtoEActive, isFalse);
    });

    test('programmer setRadix recovers from divide-by-zero error state', () {
      model.setMode(CalculatorMode.programmer);
      model.setRadix(RadixType.dec);
      model.inputDigit(1);
      model.divide();
      model.inputDigit(0);
      model.equals();
      expect(model.hasError, isTrue);

      model.setRadix(RadixType.hex);
      expect(model.hasError, isFalse);
      expect(model.selectedRadix, RadixType.hex);
    });

    test('pasteText supports expressions, programmer suffixes, and word-width checks', () {
      // Standard expression with trailing '='
      expect(model.pasteText('12+30='), isTrue);
      expect(model.display, '42');

      // Scientific parenthesized expression
      model.setMode(CalculatorMode.scientific);
      expect(model.pasteText('(2+3)*4='), isTrue);
      expect(model.display, '20');

      // Programmer suffix & word-width overflow check
      model.setMode(CalculatorMode.programmer);
      model.setWordSize(WordSize.byte);
      model.setRadix(RadixType.hex);
      expect(model.pasteText('0xFFu'), isTrue);
      expect(model.hexValue.replaceAll(' ', ''), 'FF');
      // 0x1FF overflows 8-bit BYTE -> rejected with error state
      expect(model.pasteText('0x1FF'), isFalse);
      expect(model.hasError, isTrue);
    });

    test('pasteText clears existing input, parses scientific & rejects junk', () {
      model.inputDigit(5);
      expect(model.pasteText('123'), isTrue);
      expect(model.display, '123');

      // Scientific notation in standard mode expands cleanly
      expect(model.pasteText('1.5e-3'), isTrue);
      expect(model.display, '0.0015');

      // Invalid clipboard text triggers engine paste error state (matching Windows Calculator)
      expect(model.pasteText('abc123'), isFalse);
      expect(model.hasError, isTrue);
      model.clear();
      expect(model.hasError, isFalse);

      // Programmer mode radix prefix & separator support
      model.setMode(CalculatorMode.programmer);
      model.setRadix(RadixType.hex);
      expect(model.pasteText('0xFF_00'), isTrue);
      expect(model.hexValue.replaceAll(' ', ''), 'FF00');
      expect(model.pasteText('0b1010'), isFalse); // mismatched prefix in HEX
      expect(model.hasError, isTrue);
    });
  });

  group('PasteParser & UnitConverterModel', () {
    test('PasteParser rejects invalid programmer digits and overly long text', () {
      expect(
        PasteParser.parseCalculatorText(
          '102',
          mode: CalculatorMode.programmer,
          radix: RadixType.bin,
        ),
        isNull,
      );
      expect(
        PasteParser.parseCalculatorText(
          '1' * 600,
          mode: CalculatorMode.standard,
        ),
        isNull,
      );
    });

    test('PasteParser.cleanForCopy strips group separators and keeps errors', () {
      expect(PasteParser.cleanForCopy('1,234,567.89'), '1234567.89');
      expect(
        PasteParser.cleanForCopy('FF 00', isProgrammer: true),
        'FF00',
      );
      expect(
        PasteParser.cleanForCopy('1111 0000', isProgrammer: true),
        '11110000',
      );
      expect(
        PasteParser.cleanForCopy('Cannot divide by zero'),
        'Cannot divide by zero',
      );
    });

    test('UnitConverterService parses comma-formatted suggested values >= 1,000', () {
      expect(UnitConverterService.parseSuggestedValue('1,234.5'), 1234.5);
      expect(UnitConverterService.parseSuggestedValue('0'), 0.0);
      expect(UnitConverterService.sanitizePasteText('abc'), isNull);
      expect(UnitConverterService.sanitizePasteText('-12.5', allowNegative: false), isNull);
      expect(UnitConverterService.sanitizePasteText('-12.5', allowNegative: true), '-12.5');
      // Unicode minus U+2212 and 15-digit limit
      expect(
        UnitConverterService.sanitizePasteText('\u221242.5', allowNegative: true),
        '-42.5',
      );
      expect(UnitConverterService.sanitizePasteText('1' * 16), isNull);
    });

    test('UnitConverterModel preserves input when changing toUnit and caches in session', () {
      // Category 1 = Length
      final converter = UnitConverterModel(
        categoryId: 1,
        allowNegative: false,
      );
      addTearDown(converter.dispose);

      converter.inputDigit(1);
      converter.inputDigit(2);
      expect(converter.value1, '12');

      // Changing target unit (unit2 while row1 active) must NOT wipe next digit
      final altUnit = converter.units.firstWhere(
        (u) => u.id != converter.unit1?.id && u.id != converter.unit2?.id,
      );
      converter.setUnit2(altUnit);
      converter.inputDigit(3);
      expect(converter.value1, '123');

      // Whimsical suggestions capped at max 1
      final whimsicalCount = converter.suggestions
          .where((s) => s['isWhimsical'] == true)
          .length;
      expect(whimsicalCount, lessThanOrEqualTo(1));

      // Session cache retains values & selection across page switches
      UnitConverterSessionStore.clear();
      addTearDown(UnitConverterSessionStore.clear);
      final cachedA = UnitConverterSessionStore.obtain(
        key: 'length_test',
        create: () => UnitConverterModel(categoryId: 1, allowNegative: false),
      );
      cachedA.inputDigit(7);
      cachedA.selectRow(row1: false);
      final savedRow1 = cachedA.value1;
      final savedRow2 = cachedA.value2;
      final cachedB = UnitConverterSessionStore.obtain(
        key: 'length_test',
        create: () => UnitConverterModel(categoryId: 1, allowNegative: false),
      );
      expect(identical(cachedA, cachedB), isTrue);
      expect(cachedB.isRow1Selected, isFalse);
      expect(cachedB.value1, savedRow1);
      expect(cachedB.value2, savedRow2);
      expect(cachedB.value1, isNot('0'));
    });

    test('UnitConverterModel keeps valid state on bad paste and supports row swap', () {
      // Category 2 = Temperature (allowNegative: true)
      final converter = UnitConverterModel(
        categoryId: 2,
        allowNegative: true,
      );
      addTearDown(converter.dispose);

      expect(converter.units, isNotEmpty);
      converter.inputDigit(1);
      converter.inputDigit(0);
      converter.inputDigit(0);
      final beforeBadPaste = converter.value1;

      // Bad paste returns false and leaves current display intact
      expect(converter.pasteText('not-a-number'), isFalse);
      expect(converter.value1, beforeBadPaste);

      // Switch to Row 2 and negate without losing value
      final prevRow2 = converter.value2;
      converter.selectRow(row1: false);
      expect(converter.isRow1Selected, isFalse);
      expect(converter.value2, prevRow2);

      // Typing a new digit after switching clears Row 2 and starts fresh
      converter.inputDigit(3);
      converter.inputDigit(2);
      expect(converter.value2, '32');
    });
  });

  group('KeyboardHandler (Flutter HardwareKeyboard)', () {
    late CalculatorService service;
    late CalculatorModel model;

    setUp(() {
      service = CalculatorService();
      model = CalculatorModel(service: service);
    });

    tearDown(() async {
      await model.dispose();
    });

    KeyDownEvent keyDown(LogicalKeyboardKey key, {String? character}) {
      return KeyDownEvent(
        physicalKey: PhysicalKeyboardKey.keyA,
        logicalKey: key,
        character: character,
        timeStamp: Duration.zero,
      );
    }

    test('dispatches layout-independent character input and respects popup guard', () {
      var popupOpen = false;
      final handler = KeyboardHandler(
        modelProvider: () => model,
        pageIdProvider: () => PageIDs.standard,
        navigateTo: (_) {},
        isPopupOpenProvider: () => popupOpen,
        isDrawerOpenProvider: () => false,
        isEditableFocusedProvider: () => false,
        useMetaModifier: false,
      );

      expect(handler.handleKeyEvent(keyDown(LogicalKeyboardKey.digit5, character: '5')), isTrue);
      expect(handler.handleKeyEvent(keyDown(LogicalKeyboardKey.add, character: '+')), isTrue);
      expect(handler.handleKeyEvent(keyDown(LogicalKeyboardKey.digit3, character: '3')), isTrue);
      expect(handler.handleKeyEvent(keyDown(LogicalKeyboardKey.enter)), isTrue);
      expect(model.display, '8');

      // When a flyout/dialog popup is open, keys must not penetrate
      popupOpen = true;
      expect(handler.handleKeyEvent(keyDown(LogicalKeyboardKey.escape)), isFalse);
      expect(model.display, '8');
    });

    test('disables history and memory shortcuts while Always on Top', () async {
      var historyToggled = false;
      model.onToggleHistoryPanel = () => historyToggled = true;
      await model.setAlwaysOnTop(true);

      final handler = KeyboardHandler(
        modelProvider: () => model,
        pageIdProvider: () => PageIDs.standard,
        navigateTo: (_) {},
        isPopupOpenProvider: () => false,
        isDrawerOpenProvider: () => false,
        isEditableFocusedProvider: () => false,
        useMetaModifier: false,
      );

      expect(
        handler.handleKeyEvent(
          keyDown(LogicalKeyboardKey.keyH),
          controlPressed: true,
        ),
        isFalse,
      );
      expect(historyToggled, isFalse);

      expect(
        handler.handleKeyEvent(
          keyDown(LogicalKeyboardKey.keyM),
          controlPressed: true,
        ),
        isFalse,
      );
      expect(model.hasMemory, isFalse);

      // Alt+2 and Ctrl+E mode switches are blocked while Always on Top
      var navigated = false;
      final navHandler = KeyboardHandler(
        modelProvider: () => model,
        pageIdProvider: () => PageIDs.standard,
        navigateTo: (_) => navigated = true,
        isPopupOpenProvider: () => false,
        isDrawerOpenProvider: () => false,
        isEditableFocusedProvider: () => false,
        overlayDismissProvider: () => null,
        useMetaModifier: false,
      );
      expect(
        navHandler.handleKeyEvent(
          keyDown(LogicalKeyboardKey.digit2),
          altPressed: true,
        ),
        isFalse,
      );
      expect(
        navHandler.handleKeyEvent(
          keyDown(LogicalKeyboardKey.keyE),
          controlPressed: true,
        ),
        isFalse,
      );
      expect(navigated, isFalse);
    });

    test('overlay guard blocks calculator keys and dismisses on Escape', () {
      model.inputDigit(9);
      var dismissed = false;
      final handler = KeyboardHandler(
        modelProvider: () => model,
        pageIdProvider: () => PageIDs.standard,
        navigateTo: (_) {},
        isPopupOpenProvider: () => false,
        isDrawerOpenProvider: () => false,
        isEditableFocusedProvider: () => false,
        overlayDismissProvider: () => dismissed ? null : () => dismissed = true,
        useMetaModifier: false,
      );

      // Digit key is swallowed while overlay is open
      expect(
        handler.handleKeyEvent(keyDown(LogicalKeyboardKey.digit5, character: '5')),
        isTrue,
      );
      expect(model.display, '9');

      // Escape dismisses overlay without clearing calculator
      expect(handler.handleKeyEvent(keyDown(LogicalKeyboardKey.escape)), isTrue);
      expect(dismissed, isTrue);
      expect(model.display, '9');
    });

    test('supports DateCalc Ctrl+C and Scientific U/I/J/X shortcuts', () {
      var dateCopied = false;
      DateCalculationPage.activeCopyCallback = () => dateCopied = true;
      addTearDown(() => DateCalculationPage.activeCopyCallback = null);

      final dateHandler = KeyboardHandler(
        modelProvider: () => model,
        pageIdProvider: () => PageIDs.dateCalculation,
        navigateTo: (_) {},
        isPopupOpenProvider: () => false,
        isDrawerOpenProvider: () => false,
        isEditableFocusedProvider: () => false,
        overlayDismissProvider: () => null,
        useMetaModifier: false,
      );
      expect(
        dateHandler.handleKeyEvent(
          keyDown(LogicalKeyboardKey.keyC),
          controlPressed: true,
        ),
        isTrue,
      );
      expect(dateCopied, isTrue);

      // Scientific sec (U) on 0 degrees == 1, and X triggers exp
      model.setMode(CalculatorMode.scientific);
      final sciHandler = KeyboardHandler(
        modelProvider: () => model,
        pageIdProvider: () => PageIDs.scientific,
        navigateTo: (_) {},
        isPopupOpenProvider: () => false,
        isDrawerOpenProvider: () => false,
        isEditableFocusedProvider: () => false,
        overlayDismissProvider: () => null,
        useMetaModifier: false,
      );
      expect(
        sciHandler.handleKeyEvent(keyDown(LogicalKeyboardKey.keyU, character: 'u')),
        isTrue,
      );
      expect(model.display, '1');

      model.clear();
      model.inputDigit(2);
      expect(
        sciHandler.handleKeyEvent(keyDown(LogicalKeyboardKey.keyX, character: 'x')),
        isTrue,
      );
      expect(model.display, contains('e+'));
    });
  });

  group('Localized error display & error-state widgets', () {
    testWidgets('CalculationResult localizes engine errors in zh locale', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const SizedBox(
            width: 300,
            height: 70,
            child: CalculationResult(
              result: 'Cannot divide by zero',
              hasError: true,
            ),
          ),
          locale: const Locale('zh'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('除数不能为零'), findsOneWidget);
    });

    testWidgets('CalculatorProgrammerBitFlipPanel disables bits when hasError', (
      tester,
    ) async {
      var toggled = false;
      await tester.pumpWidget(
        _wrapWithApp(
          SizedBox(
            width: 400,
            height: 260,
            child: CalculatorProgrammerBitFlipPanel(
              wordSize: WordSize.byte,
              hasError: true,
              onBitToggled: (_) => toggled = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final buttons = tester.widgetList<TextButton>(find.byType(TextButton));
      expect(buttons.every((b) => b.onPressed == null), isTrue);
      expect(toggled, isFalse);
    });

    testWidgets('RadixButton BIN wraps 64-bit value without ellipsis', (
      tester,
    ) async {
      final bin64 = List.filled(16, '1111').join(' ');
      await tester.pumpWidget(
        _wrapWithApp(
          SizedBox(
            width: 280,
            child: RadixButton(
              radix: RadixType.bin,
              isSelected: true,
              value: bin64,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final textWidget = tester.widget<Text>(find.text(bin64));
      expect(textWidget.maxLines, isNull);
      expect(textWidget.overflow, TextOverflow.visible);
    });

    testWidgets('StandardCalculatorPage AoT keeps functions at 394px and hides below 394px', (
      tester,
    ) async {
      final calcService = CalculatorService();
      final calcModel = CalculatorModel(service: calcService);
      await calcModel.setAlwaysOnTop(true);

      if (di.isRegistered<CalculatorModel>()) {
        await di.unregister<CalculatorModel>();
      }
      di.registerSingleton<CalculatorModel>(calcModel);
      addTearDown(() async {
        if (di.isRegistered<CalculatorModel>()) {
          await di.unregister<CalculatorModel>();
        }
        await calcModel.dispose();
      });

      // At 320x394 (Windows Calculator default AoT height): standard functions stay visible
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(320, 394);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapWithApp(const StandardCalculatorPage()));
      await tester.pumpAndSettle();
      expect(find.byType(InvertButton), findsOneWidget);
      expect(find.byType(XPower2Button), findsOneWidget);
      expect(find.byType(SquareRootButton), findsOneWidget);

      // Below 394px (e.g. 320x340): standard functions fold away
      tester.view.physicalSize = const Size(320, 340);
      await tester.pumpWidget(_wrapWithApp(const StandardCalculatorPage()));
      await tester.pumpAndSettle();
      expect(find.byType(InvertButton), findsNothing);
      expect(find.byType(XPower2Button), findsNothing);
      expect(find.byType(SquareRootButton), findsNothing);
    });

    testWidgets('OpenParenthesisButton inherits disabled foreground color on subscript', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const SizedBox(
            width: 80,
            height: 48,
            child: OpenParenthesisButton(count: 2, onPressed: null),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final richText = tester.widget<Text>(find.byType(Text).first);
      final subscriptText = tester.widget<Text>(find.text('2'));
      expect(richText.textSpan?.style?.color, isNotNull);
      expect(subscriptText.style?.color, richText.textSpan?.style?.color);
    });

    test('createLightTheme and createDarkTheme apply exact custom accent color', () {
      const green = Color(0xFF00AA55);
      const yellow = Color(0xFFFFEE58);

      final lightGreen = createLightTheme(color: green);
      final darkGreen = createDarkTheme(color: green);
      expect(lightGreen.colorScheme.primary, green);
      expect(darkGreen.colorScheme.primary, green);
      expect(lightGreen.colorScheme.onPrimary, Colors.white);

      final lightYellow = createLightTheme(color: yellow);
      expect(lightYellow.colorScheme.primary, yellow);
      expect(lightYellow.colorScheme.onPrimary, Colors.black);

      final defaultTheme = createLightTheme(color: kCalculatorAppDefaultColor);
      expect(defaultTheme.colorScheme.primary, kCalculatorAppDefaultColor);
    });

    testWidgets('ThemeSection switches to dropdown on compact screens and tiles on wide screens', (
      tester,
    ) async {
      final prefs = InMemoryAppPreferences();
      final settingsService = SettingsService(preferences: prefs);
      final settingsModel = SettingsModel(service: settingsService);

      if (di.isRegistered<SettingsModel>()) {
        await di.unregister<SettingsModel>();
      }
      di.registerSingleton<SettingsModel>(settingsModel);
      addTearDown(() async {
        if (di.isRegistered<SettingsModel>()) {
          await di.unregister<SettingsModel>();
        }
        await settingsModel.dispose();
        await settingsService.dispose();
      });

      // Compact screen (340px): dropdown selector instead of 3 stacked ThemeTile cards
      await tester.pumpWidget(
        _wrapWithApp(
          const SingleChildScrollView(
            child: SizedBox(width: 340, child: ThemeSection()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DropdownButton<int>), findsOneWidget);
      expect(find.byType(ThemeTile), findsNothing);

      // Selecting Dark from dropdown updates SettingsModel
      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark').last);
      await tester.pumpAndSettle();
      expect(settingsModel.themeIndex, ThemeMode.dark.index);

      // Wide screen (640px): tiled preview cards
      await tester.pumpWidget(
        _wrapWithApp(
          const SingleChildScrollView(
            child: SizedBox(width: 640, child: ThemeSection()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ThemeTile), findsNWidgets(3));
      expect(find.byType(DropdownButton<int>), findsNothing);
    });

    testWidgets('Always-on-Top transition animates smoothly without overflow', (
      tester,
    ) async {
      final calcService = CalculatorService();
      final calcModel = CalculatorModel(service: calcService);
      final routingManager = RoutingManager(initialPageId: PageIDs.standard);

      if (di.isRegistered<CalculatorModel>()) {
        await di.unregister<CalculatorModel>();
      }
      if (di.isRegistered<RoutingManager>()) {
        await di.unregister<RoutingManager>();
      }
      di.registerSingleton<CalculatorModel>(calcModel);
      di.registerSingleton<RoutingManager>(routingManager);
      addTearDown(() async {
        if (di.isRegistered<CalculatorModel>()) {
          await di.unregister<CalculatorModel>();
        }
        if (di.isRegistered<RoutingManager>()) {
          await di.unregister<RoutingManager>();
        }
        routingManager.dispose();
        await calcModel.dispose();
      });

      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(340, 540);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapWithApp(const StandardCalculatorPage()));
      await tester.pumpAndSettle();
      expect(find.byType(MemoryControls), findsOneWidget);

      // Switch to Always-on-Top and step through intermediate frames
      await calcModel.setAlwaysOnTop(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.byType(MemoryControls), findsNothing);

      // Return to full view and step through intermediate frames
      await calcModel.setAlwaysOnTop(false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.byType(MemoryControls), findsOneWidget);

      // Unmount StandardCalculatorPage before tearDown unregisters CalculatorModel
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('CalculatorBodyWithDock animates bottom overlay open/close and side dock show/hide', (
      tester,
    ) async {
      final calcService = CalculatorService();
      final calcModel = CalculatorModel(service: calcService);
      addTearDown(calcModel.dispose);

      var isDocked = false;
      HistoryMemoryTab? overlayTab;
      late StateSetter hostSetState;

      await tester.pumpWidget(
        _wrapWithApp(
          StatefulBuilder(
            builder: (context, setState) {
              hostSetState = setState;
              return SizedBox(
                width: 640,
                height: 520,
                child: CalculatorBodyWithDock(
                  mainContent: const ColoredBox(color: Colors.transparent),
                  model: calcModel,
                  showHistoryTab: true,
                  isDocked: isDocked,
                  narrowOverlayTab: overlayTab,
                  onDismissOverlay: () => setState(() => overlayTab = null),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NarrowHistoryMemoryOverlay), findsNothing);
      expect(find.byType(HistoryMemoryPanel), findsNothing);

      // 1. Open bottom overlay with slide-up animation
      hostSetState(() => overlayTab = HistoryMemoryTab.history);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.byType(NarrowHistoryMemoryOverlay), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();

      // 2. Dismiss bottom overlay: stays mounted during slide-down, unmounts after settle
      hostSetState(() => overlayTab = null);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.byType(NarrowHistoryMemoryOverlay), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.byType(NarrowHistoryMemoryOverlay), findsNothing);

      // 3. Widen window -> side dock animates in without intermediate overflow
      hostSetState(() => isDocked = true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(HistoryMemoryPanel), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();

      // 4. Narrow window -> side dock animates out and unmounts cleanly
      hostSetState(() => isDocked = false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.byType(HistoryMemoryPanel), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.byType(HistoryMemoryPanel), findsNothing);
    });
  });

  group('nativeapi integration (AppPreferences, AppInfo, Window helper)', () {
    test('InMemoryAppPreferences persists typed values and supports remove', () async {
      final prefs = InMemoryAppPreferences();
      expect(prefs.getString('k_str'), isNull);
      expect(prefs.getBool('k_bool'), isNull);
      expect(prefs.getInt('k_int'), isNull);
      expect(prefs.getDouble('k_dbl'), isNull);

      await prefs.setString('k_str', 'standard');
      await prefs.setBool('k_bool', true);
      await prefs.setInt('k_int', 540);
      await prefs.setDouble('k_dbl', 3.14);

      expect(prefs.getString('k_str'), 'standard');
      expect(prefs.getBool('k_bool'), isTrue);
      expect(prefs.getInt('k_int'), 540);
      expect(prefs.getDouble('k_dbl'), 3.14);

      await prefs.remove('k_str');
      expect(prefs.getString('k_str'), isNull);
      prefs.dispose();
    });

    test('NativeAppPreferences round-trips and cleans up via nativeapi FFI', () async {
      final prefs = NativeAppPreferences(scope: 'calculator_unit_test_tmp');
      addTearDown(() async {
        await prefs.remove('test_str');
        await prefs.remove('test_bool');
        await prefs.remove('test_int');
        prefs.dispose();
      });

      await prefs.setString('test_str', 'scientific');
      await prefs.setBool('test_bool', true);
      await prefs.setInt('test_int', 420);

      expect(prefs.getString('test_str'), 'scientific');
      expect(prefs.getBool('test_bool'), isTrue);
      expect(prefs.getInt('test_int'), 420);

      await prefs.remove('test_str');
      expect(prefs.getString('test_str'), isNull);
    });

    test('AppModel.resolveAppVersion and resolveCurrentWindow are test-safe', () {
      final version = AppModel.resolveAppVersion();
      expect(version, isNotEmpty);

      // Headless unit test runner has no GUI window; helper must return null without throwing
      final window = resolveCurrentWindow();
      window?.dispose();
    });

    test('AndroidAppPreferences reads preloaded cache and writes through to bridge', () async {
      final persisted = <String, String>{'themeIndex': '2'};
      final prefs = AndroidAppPreferences(
        initialValues: persisted,
        onPersistSet: (k, v) async {
          persisted[k] = v;
          return true;
        },
        onPersistRemove: (k) async {
          persisted.remove(k);
          return true;
        },
      );

      expect(prefs.getInt('themeIndex'), 2);
      await prefs.setBool('useCustomThemeColor', true);
      await prefs.setString('selectedPage', PageIDs.scientific);
      expect(prefs.getBool('useCustomThemeColor'), isTrue);
      expect(persisted['useCustomThemeColor'], 'true');
      expect(persisted['selectedPage'], PageIDs.scientific);

      await prefs.remove('selectedPage');
      expect(prefs.getString('selectedPage'), isNull);
      expect(persisted.containsKey('selectedPage'), isFalse);
    });

    testWidgets('DesktopHomePage omits AppTitleBar and applies SafeArea in mobile mode', (
      tester,
    ) async {
      final calcService = CalculatorService();
      final calcModel = CalculatorModel(service: calcService);
      final routingManager = RoutingManager(initialPageId: PageIDs.standard);

      if (di.isRegistered<CalculatorModel>()) {
        await di.unregister<CalculatorModel>();
      }
      if (di.isRegistered<RoutingManager>()) {
        await di.unregister<RoutingManager>();
      }
      di.registerSingleton<CalculatorModel>(calcModel);
      di.registerSingleton<RoutingManager>(routingManager);
      addTearDown(() async {
        if (di.isRegistered<CalculatorModel>()) {
          await di.unregister<CalculatorModel>();
        }
        if (di.isRegistered<RoutingManager>()) {
          await di.unregister<RoutingManager>();
        }
        routingManager.dispose();
        await calcModel.dispose();
      });

      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrapWithApp(const DesktopHomePage(isDesktopOverride: false)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppTitleBar), findsNothing);
      expect(find.byType(SafeArea), findsAtLeastNWidgets(1));
      expect(find.byType(AnnotatedRegion<SystemUiOverlayStyle>), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
