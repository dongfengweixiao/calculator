import 'package:wincalc_engine/wincalc_engine.dart';

/// Calculator mode
enum CalculatorMode { standard, scientific, programmer }

/// Calculator service wrapping `wincalc_engine`'s high-level [Calculator].
class CalculatorService {
  Calculator? _calculator;

  /// Whether the calculator is initialized
  bool get isInitialized => _calculator != null && !_calculator!.isDisposed;

  /// Initialize the calculator
  void initialize() {
    if (isInitialized) return;
    _calculator = Calculator();
  }

  /// Dispose the calculator
  void dispose() {
    _calculator?.dispose();
    _calculator = null;
  }

  /// Set calculator mode
  void setMode(CalculatorMode mode) {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return;
    switch (mode) {
      case CalculatorMode.standard:
        calc.setStandardMode();
      case CalculatorMode.scientific:
        calc.setScientificMode();
      case CalculatorMode.programmer:
        calc.setProgrammerMode();
    }
  }

  /// Set the radix (number base) for programmer mode
  void setRadix(CalcRadixType radix) {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return;
    calc.radix = radix;
  }

  /// Get the current radix numeric value (16/10/8/2)
  int getRadix() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) {
      return CalcRadixType.CALC_RADIX_DECIMAL.value;
    }
    return calc.radix.value;
  }

  /// Get the current angle type from engine (0=Degree, 1=Radian, 2=Gradian)
  int getAngleType() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return 0;
    return calc.angleType.value;
  }

  /// Get the current word size from engine (0=QWORD, 1=DWORD, 2=WORD, 3=BYTE)
  int getWordSize() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) {
      return CalcWordType.CALC_WORD_QWORD.value;
    }
    return calc.wordWidth.value;
  }

  /// Send a command to the calculator
  void sendCommand(int command) {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return;
    calc.sendCommand(command);
  }

  /// Trigger the engine's invalid-paste error display state
  void displayPasteError() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return;
    calc.displayPasteError();
  }

  /// Get bit position command for programmer mode bit flip
  int getBitPositionCommand(int bitNumber) {
    if (bitNumber < 0 || bitNumber > 63) {
      throw ArgumentError('Bit number must be between 0 and 63');
    }
    return calc_cmd_binpos(bitNumber);
  }

  /// Get the primary display text
  String getPrimaryDisplay() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return '0';
    final text = calc.primaryDisplay;
    return text.isEmpty ? '0' : text;
  }

  /// Get the expression display text
  String getExpression() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return '';
    return calc.expression;
  }

  /// Check if the calculator has an error
  bool hasError() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return false;
    return calc.hasError;
  }

  /// Check if input is empty
  bool isInputEmpty() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return true;
    return calc.isInputEmpty;
  }

  /// Whether the engine is currently showing a loaded history item
  bool isInHistoryLoadMode() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return false;
    return calc.isInHistoryLoadMode;
  }

  /// Active decimal separator character
  String getDecimalSeparator() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return '.';
    final sep = calc.decimalSeparator;
    return sep.isEmpty ? '.' : sep;
  }

  // ============================================================================
  // Programmer Mode - Base Conversions
  // ============================================================================

  String getResultHex() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return '0';
    final text = calc.hexResult;
    return text.isEmpty ? '0' : text;
  }

  String getResultDec() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return '0';
    final text = calc.decResult;
    return text.isEmpty ? '0' : text;
  }

  String getResultOct() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return '0';
    final text = calc.octResult;
    return text.isEmpty ? '0' : text;
  }

  String getResultBin() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return '0';
    final text = calc.binResult;
    return text.isEmpty ? '0' : text;
  }

  String getBinaryDisplay() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return '0' * 64;
    final text = calc.binaryDisplay;
    return text.isEmpty ? '0' * 64 : text;
  }

  // ============================================================================
  // Memory Functions
  // ============================================================================

  void memoryStore() => _calculator?.memoryStore();
  void memoryRecall() => _calculator?.memoryRecall();
  void memoryAdd() => _calculator?.memoryAdd();
  void memorySubtract() => _calculator?.memorySubtract();
  void memoryClear() => _calculator?.memoryClearAll();

  int getMemoryCount() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return 0;
    return calc.memoryCount;
  }

  String? getMemoryAt(int index) {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return null;
    if (index < 0 || index >= calc.memoryCount) return null;
    final val = calc.getMemoryAt(index);
    return val.isEmpty ? null : val;
  }

  void memoryRecallAt(int index) => _calculator?.memoryLoadAt(index);
  void memoryClearAt(int index) => _calculator?.memoryClearAt(index);
  void memoryAddAt(int index) => _calculator?.memoryAddAt(index);
  void memorySubtractAt(int index) => _calculator?.memorySubtractAt(index);

  // ============================================================================
  // History Functions
  // ============================================================================

  int getHistoryCount() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return 0;
    return calc.historyCount;
  }

  String? getHistoryExpressionAt(int index) {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return null;
    if (index < 0 || index >= calc.historyCount) return null;
    final item = calc.getHistoryItemAt(index);
    return item.expression.isEmpty ? null : item.expression;
  }

  String? getHistoryResultAt(int index) {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return null;
    if (index < 0 || index >= calc.historyCount) return null;
    final item = calc.getHistoryItemAt(index);
    return item.result.isEmpty ? null : item.result;
  }

  void loadHistoryAt(int index) => _calculator?.loadHistoryAt(index);
  void removeHistoryAt(int index) => _calculator?.removeHistoryAt(index);
  void clearHistory() => _calculator?.clearHistory();

  // ============================================================================
  // Parenthesis
  // ============================================================================

  int getParenthesisCount() {
    final calc = _calculator;
    if (calc == null || calc.isDisposed) return 0;
    return calc.parenthesisCount;
  }
}
