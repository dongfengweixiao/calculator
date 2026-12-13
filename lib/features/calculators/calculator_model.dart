import 'package:flutter/services.dart';
import 'package:safe_change_notifier/safe_change_notifier.dart';
import 'package:wincalc_engine/wincalc_engine.dart';

import '../../core/services/calculator_service.dart';
import '../../core/services/input/paste_parser.dart';
import 'angle_mode_types.dart';
import 'radix_types.dart';
import 'shift_types.dart';
import 'trig_types.dart';
import 'word_size_types.dart';

/// 单条历史记录数据（保留引擎原始索引，便于按倒序展示后精准加载/删除）
class CalculatorHistoryEntry {
  final int engineIndex;
  final String expression;
  final String result;

  const CalculatorHistoryEntry({
    required this.engineIndex,
    required this.expression,
    required this.result,
  });
}

/// 计算器 Model
///
/// 封装 CalculatorService，提供状态管理和 UI 操作方法。
/// 所有计算器页面（标准/科学/程序员）共享同一个 Model 和 Service 实例。
/// 进入不同页面时通过 [setMode] 切换 CalcEngine 模式。
class CalculatorModel extends SafeChangeNotifier {
  CalculatorModel({
    required CalculatorService service,
    bool ownsService = true,
    Future<void> Function(bool enable)? onAlwaysOnTopChanged,
  }) : _service = service,
       _ownsService = ownsService,
       _onAlwaysOnTopChanged = onAlwaysOnTopChanged {
    _service.initialize();
    _service.setMode(CalculatorMode.standard);
    _refresh(refreshHistory: true, refreshMemory: true);
  }

  final CalculatorService _service;
  final bool _ownsService;
  final Future<void> Function(bool enable)? _onAlwaysOnTopChanged;

  CalculatorMode _currentMode = CalculatorMode.standard;
  CalculatorMode get currentMode => _currentMode;

  String _display = '0';
  String get display => _display;

  String _expression = '';
  String get expression => _expression;

  bool _hasError = false;
  bool get hasError => _hasError;

  bool _isInputEmpty = true;
  bool get isInputEmpty => _isInputEmpty;

  String _hexValue = '0';
  String get hexValue => _hexValue;

  String _decValue = '0';
  String get decValue => _decValue;

  String _octValue = '0';
  String get octValue => _octValue;

  String _binValue = '0';
  String get binValue => _binValue;

  String _rawBinary64 = '0' * 64;
  String get rawBinary64 => _rawBinary64;

  RadixType _selectedRadix = RadixType.dec;
  RadixType get selectedRadix => _selectedRadix;

  int _parenCount = 0;
  int get parenCount => _parenCount;

  WordSize _wordSize = WordSize.qword;
  WordSize get wordSize => _wordSize;

  ShiftType _shiftType = ShiftType.arithmetic;
  ShiftType get shiftType => _shiftType;

  AngleMode _angleMode = AngleMode.degree;
  AngleMode get angleMode => _angleMode;

  bool _isFtoEActive = false;
  bool get isFtoEActive => _isFtoEActive;

  bool _isFtoEEnabled = true;
  bool get isFtoEEnabled => _isFtoEEnabled;

  List<CalculatorHistoryEntry> _historyItems = const [];
  List<CalculatorHistoryEntry> get historyItems => _historyItems;

  List<String> _memoryItems = const [];
  List<String> get memoryItems => _memoryItems;
  bool get hasMemory => _memoryItems.isNotEmpty;

  bool _isAlwaysOnTop = false;
  bool get isAlwaysOnTop => _isAlwaysOnTop;

  /// Optional callback invoked by Ctrl+H shortcut to toggle narrow history sheet
  VoidCallback? onToggleHistoryPanel;

  void _refresh({bool refreshHistory = false, bool refreshMemory = false}) {
    _display = _service.getPrimaryDisplay();
    _expression = _service.getExpression();
    _hasError = _service.hasError();
    _isInputEmpty = _service.isInputEmpty();

    // 按当前模式按需同步 FFI 状态，避免常规按键产生大量无意义的堆分配
    if (_currentMode == CalculatorMode.programmer) {
      _hexValue = _service.getResultHex();
      _decValue = _service.getResultDec();
      _octValue = _service.getResultOct();
      _binValue = formatBinary(_service.getResultBin());
      _rawBinary64 = _service.getBinaryDisplay();
      _selectedRadix = _radixFromEngine(_service.getRadix());
      _wordSize = _wordSizeFromEngine(_service.getWordSize());

      // 程序员模式选中 BIN 且非错误状态时，主显示区使用格式化后的二进制字符串
      if (!_hasError && _selectedRadix == RadixType.bin) {
        _display = _binValue;
      }
    }

    if (_currentMode != CalculatorMode.standard) {
      _parenCount = _service.getParenthesisCount();
    } else {
      _parenCount = 0;
    }

    if (_currentMode == CalculatorMode.scientific) {
      final angleType = _service.getAngleType();
      _angleMode = switch (angleType) {
        0 => AngleMode.degree,
        1 => AngleMode.radian,
        2 => AngleMode.grads,
        _ => AngleMode.degree,
      };
      // 对标微软计算器：刚加载历史记录后临时禁用 F-E，直到下一次输入
      _isFtoEEnabled = !_service.isInHistoryLoadMode();
    } else {
      _isFtoEEnabled = true;
    }

    // 同步历史记录（程序员模式无历史；其余模式仅在显式变更或条目数变化时全量读取）
    if (_currentMode == CalculatorMode.programmer) {
      if (_historyItems.isNotEmpty) {
        _historyItems = const [];
      }
    } else {
      final histCount = _service.getHistoryCount();
      if (refreshHistory || histCount != _historyItems.length) {
        final histList = <CalculatorHistoryEntry>[];
        for (int i = histCount - 1; i >= 0; i--) {
          final expr = _service.getHistoryExpressionAt(i) ?? '';
          final res = _service.getHistoryResultAt(i) ?? '';
          if (expr.isNotEmpty || res.isNotEmpty) {
            histList.add(
              CalculatorHistoryEntry(
                engineIndex: i,
                expression: expr,
                result: res,
              ),
            );
          }
        }
        _historyItems = List.unmodifiable(histList);
      }
    }

    // 同步多槽位记忆列表（仅在显式变更或数量变化时全量读取）
    final memCount = _service.getMemoryCount();
    if (refreshMemory || memCount != _memoryItems.length) {
      final memList = <String>[];
      for (int i = 0; i < memCount; i++) {
        final val = _service.getMemoryAt(i);
        if (val != null) {
          memList.add(val);
        }
      }
      _memoryItems = List.unmodifiable(memList);
    }

    notifyListeners();
  }

  static WordSize _wordSizeFromEngine(int value) => switch (value) {
    3 || 8 => WordSize.byte,
    2 || 16 => WordSize.word,
    1 || 32 => WordSize.dword,
    _ => WordSize.qword,
  };

  /// 设置计算器模式（标准/科学/程序员）
  void setMode(CalculatorMode mode, {bool force = false}) {
    if (_isAlwaysOnTop && mode != CalculatorMode.standard) {
      setAlwaysOnTop(false);
    }
    if (!force && _currentMode == mode) return;
    // 离开科学模式前向引擎关闭 F-E，防止再次切回科学模式时 CEngine m_nFE 仍残留为 Scientific
    if (_currentMode == CalculatorMode.scientific && _isFtoEActive) {
      _service.sendCommand(CMD_FE);
      _isFtoEActive = false;
    }
    _currentMode = mode;
    _isFtoEActive = false;
    _service.setMode(mode);
    _refresh(refreshHistory: true, refreshMemory: true);
  }

  /// 切换保持在最前面（紧凑叠加层，仅标准模式）
  Future<void> setAlwaysOnTop(bool enable) async {
    if (_isAlwaysOnTop == enable) return;
    _isAlwaysOnTop = enable;
    notifyListeners();
    await _onAlwaysOnTopChanged?.call(enable);
  }

  Future<void> toggleAlwaysOnTop() => setAlwaysOnTop(!_isAlwaysOnTop);

  // 数字输入
  void inputDigit(int digit) {
    final commands = [
      CMD_0,
      CMD_1,
      CMD_2,
      CMD_3,
      CMD_4,
      CMD_5,
      CMD_6,
      CMD_7,
      CMD_8,
      CMD_9,
    ];
    if (digit >= 0 && digit <= 9) {
      _service.sendCommand(commands[digit]);
      _refresh();
    }
  }

  void inputDecimal() {
    _service.sendCommand(CMD_DECIMAL);
    _refresh();
  }

  void inputNegate() {
    _service.sendCommand(CMD_NEGATE);
    _refresh();
  }

  // 十六进制输入 (A-F)
  void inputHex(String hex) {
    final commands = {
      'A': CMD_A,
      'B': CMD_B,
      'C': CMD_C,
      'D': CMD_D,
      'E': CMD_E,
      'F': CMD_F,
    };
    final cmd = commands[hex.toUpperCase()];
    if (cmd != null) {
      _service.sendCommand(cmd);
      _refresh();
    }
  }

  // 四则运算
  void add() {
    _service.sendCommand(CMD_ADD);
    _refresh();
  }

  void subtract() {
    _service.sendCommand(CMD_SUBTRACT);
    _refresh();
  }

  void multiply() {
    _service.sendCommand(CMD_MULTIPLY);
    _refresh();
  }

  void divide() {
    _service.sendCommand(CMD_DIVIDE);
    _refresh();
  }

  void equals() {
    _service.sendCommand(CMD_EQUALS);
    _refresh(refreshHistory: true);
  }

  // 清除（CEngine 的 C/CE 不会复位 m_nFE，需像微软计算器一样先向引擎补发 CMD_FE）
  void clear() {
    if (_isFtoEActive) {
      _service.sendCommand(CMD_FE);
      _isFtoEActive = false;
    }
    _service.sendCommand(CMD_CLEAR);
    _refresh();
  }

  void clearEntry() {
    if (_isFtoEActive) {
      _service.sendCommand(CMD_FE);
      _isFtoEActive = false;
    }
    _service.sendCommand(CMD_CENTR);
    _refresh();
  }

  void backspace() {
    _service.sendCommand(CMD_BACKSPACE);
    _refresh();
  }

  // 百分比
  void percent() {
    _service.sendCommand(CMD_PERCENT);
    _refresh();
  }

  // 函数
  void reciprocal() {
    _service.sendCommand(CMD_RECIPROCAL);
    _refresh();
  }

  void square() {
    _service.sendCommand(CMD_SQUARE);
    _refresh();
  }

  void squareRoot() {
    _service.sendCommand(CMD_SQRT);
    _refresh();
  }

  void cube() {
    _service.sendCommand(CMD_CUBE);
    _refresh();
  }

  void cubeRoot() {
    _service.sendCommand(CMD_CUBEROOT);
    _refresh();
  }

  void power() {
    _service.sendCommand(CMD_POWER);
    _refresh();
  }

  void yRoot() {
    _service.sendCommand(CMD_ROOT);
    _refresh();
  }

  void pow10() {
    _service.sendCommand(CMD_POW10);
    _refresh();
  }

  void pow2() {
    _service.sendCommand(CMD_POW2);
    _refresh();
  }

  void log() {
    _service.sendCommand(CMD_LOG);
    _refresh();
  }

  void ln() {
    _service.sendCommand(CMD_LN);
    _refresh();
  }

  void logBaseY() {
    _service.sendCommand(CMD_LOGBASEY);
    _refresh();
  }

  void powE() {
    _service.sendCommand(CMD_POWE);
    _refresh();
  }

  void pi() {
    _service.sendCommand(CMD_PI);
    _refresh();
  }

  void euler() {
    _service.sendCommand(CMD_EULER);
    _refresh();
  }

  void abs() {
    _service.sendCommand(CMD_ABS);
    _refresh();
  }

  void floor() {
    _service.sendCommand(CMD_FLOOR);
    _refresh();
  }

  void ceil() {
    _service.sendCommand(CMD_CEIL);
    _refresh();
  }

  void rand() {
    _service.sendCommand(CMD_RAND);
    _refresh();
  }

  void dms() {
    _service.sendCommand(CMD_DMS);
    _refresh();
  }

  /// 将度分秒 (DMS) 转换为十进制度 (FuncFlyout 中的 →deg 按钮)
  void degreesFromDms() {
    _service.sendCommand(CMD_DEGREES);
    _refresh();
  }

  void degrees() {
    _service.sendCommand(CMD_DEG);
    _refresh();
  }

  void radian() {
    _service.sendCommand(CMD_RAD);
    _refresh();
  }

  void grads() {
    _service.sendCommand(CMD_GRAD);
    _refresh();
  }

  void exp() {
    _service.sendCommand(CMD_EXP);
    _refresh();
  }

  void ftoE() {
    if (_hasError || !_isFtoEEnabled) return;
    _service.sendCommand(CMD_FE);
    _isFtoEActive = !_isFtoEActive;
    _refresh();
  }

  void mod() {
    _service.sendCommand(CMD_MOD);
    _refresh();
  }

  // 位运算
  void and() {
    _service.sendCommand(CMD_AND);
    _refresh();
  }

  void or() {
    _service.sendCommand(CMD_OR);
    _refresh();
  }

  void not() {
    _service.sendCommand(CMD_NOT);
    _refresh();
  }

  void nand() {
    _service.sendCommand(CMD_NAND);
    _refresh();
  }

  void nor() {
    _service.sendCommand(CMD_NOR);
    _refresh();
  }

  void xor() {
    _service.sendCommand(CMD_XOR);
    _refresh();
  }

  // 位移操作
  void lsh() {
    _service.sendCommand(CMD_LSH);
    _refresh();
  }

  void rsh() {
    _service.sendCommand(CMD_RSH);
    _refresh();
  }

  void rshl() {
    _service.sendCommand(CMD_RSHL);
    _refresh();
  }

  void rol() {
    _service.sendCommand(CMD_ROL);
    _refresh();
  }

  void ror() {
    _service.sendCommand(CMD_ROR);
    _refresh();
  }

  void rolc() {
    _service.sendCommand(CMD_ROLC);
    _refresh();
  }

  void rorc() {
    _service.sendCommand(CMD_RORC);
    _refresh();
  }

  /// 设置程序员位移类型
  void setShiftType(ShiftType type) {
    if (_shiftType == type) return;
    _shiftType = type;
    notifyListeners();
  }

  /// 根据当前位移类型执行左移/循环左移
  void shiftLeft() {
    switch (_shiftType) {
      case ShiftType.arithmetic:
      case ShiftType.logical:
        lsh();
      case ShiftType.rotate:
        rol();
      case ShiftType.rotateCarry:
        rolc();
    }
  }

  /// 根据当前位移类型执行右移/循环右移
  void shiftRight() {
    switch (_shiftType) {
      case ShiftType.arithmetic:
        rsh();
      case ShiftType.logical:
        rshl();
      case ShiftType.rotate:
        ror();
      case ShiftType.rotateCarry:
        rorc();
    }
  }

  void openParen() {
    _service.sendCommand(CMD_OPENP);
    _refresh();
  }

  void closeParen() {
    _service.sendCommand(CMD_CLOSEP);
    _refresh();
  }

  void factorial() {
    _service.sendCommand(CMD_FACTORIAL);
    _refresh();
  }

  // 三角函数
  void sendTrigFunction(TrigFunction func) {
    final command = switch (func) {
      TrigFunction.sin => CMD_SIN,
      TrigFunction.cos => CMD_COS,
      TrigFunction.tan => CMD_TAN,
      TrigFunction.sec => CMD_SEC,
      TrigFunction.csc => CMD_CSC,
      TrigFunction.cot => CMD_COT,
      TrigFunction.invSin => CMD_ASIN,
      TrigFunction.invCos => CMD_ACOS,
      TrigFunction.invTan => CMD_ATAN,
      TrigFunction.invSec => CMD_ASEC,
      TrigFunction.invCsc => CMD_ACSC,
      TrigFunction.invCot => CMD_ACOT,
      TrigFunction.sinh => CMD_SINH,
      TrigFunction.cosh => CMD_COSH,
      TrigFunction.tanh => CMD_TANH,
      TrigFunction.sech => CMD_SECH,
      TrigFunction.csch => CMD_CSCH,
      TrigFunction.coth => CMD_COTH,
      TrigFunction.invSinh => CMD_ASINH,
      TrigFunction.invCosh => CMD_ACOSH,
      TrigFunction.invTanh => CMD_ATANH,
      TrigFunction.invSech => CMD_ASECH,
      TrigFunction.invCsch => CMD_ACSCH,
      TrigFunction.invCoth => CMD_ACOTH,
    };
    _service.sendCommand(command);
    _refresh();
  }

  // 字长操作
  void setWordSize(WordSize size) {
    _wordSize = size;
    final command = switch (size) {
      WordSize.qword => CMD_QWORD,
      WordSize.dword => CMD_DWORD,
      WordSize.word => CMD_WORD,
      WordSize.byte => CMD_BYTE,
    };
    _service.sendCommand(command);
    _refresh(refreshMemory: true);
  }

  // 位翻转操作
  void toggleBit(int bitIndex) {
    // 发送位操作命令
    final command = _service.getBitPositionCommand(bitIndex);
    _service.sendCommand(command);
    _refresh();
  }

  // 进制操作
  static RadixType _radixFromEngine(int value) => switch (value) {
    16 => RadixType.hex,
    8 => RadixType.oct,
    2 => RadixType.bin,
    _ => RadixType.dec,
  };

  static CalcRadixType _radixToEngine(RadixType radix) => switch (radix) {
    RadixType.hex => CalcRadixType.CALC_RADIX_HEX,
    RadixType.dec => CalcRadixType.CALC_RADIX_DECIMAL,
    RadixType.oct => CalcRadixType.CALC_RADIX_OCTAL,
    RadixType.bin => CalcRadixType.CALC_RADIX_BINARY,
  };

  /// 格式化二进制字符串，每段按4位左补0
  ///
  /// 规则：
  /// - 整个字符串为 '0' 时不填充
  /// - 其余情况每段不满4位时左侧补0至4位
  static String formatBinary(String binary) {
    final trimmed = binary.trim();
    if (trimmed.isEmpty || trimmed == '0') return '0';
    return trimmed
        .split(' ')
        .map((segment) => segment.padLeft(4, '0'))
        .join(' ');
  }

  void setRadix(RadixType radix) {
    // 对标微软计算器：错误态下切换进制先清错，否则 CEngine 会忽略进制切换命令
    if (_hasError) {
      _service.sendCommand(CMD_CLEAR);
    }
    _service.setRadix(_radixToEngine(radix));
    _refresh(refreshMemory: true);
  }

  // 内存操作
  void memoryClear() {
    _service.memoryClear();
    _refresh(refreshMemory: true);
  }

  void memoryRecall() {
    _service.memoryRecall();
    _refresh();
  }

  void memoryAdd() {
    _service.memoryAdd();
    _refresh(refreshMemory: true);
  }

  void memorySubtract() {
    _service.memorySubtract();
    _refresh(refreshMemory: true);
  }

  void memoryStore() {
    _service.memoryStore();
    _refresh(refreshMemory: true);
  }

  void memoryRecallAt(int index) {
    _service.memoryRecallAt(index);
    _refresh();
  }

  void memoryAddAt(int index) {
    _service.memoryAddAt(index);
    _refresh(refreshMemory: true);
  }

  void memorySubtractAt(int index) {
    _service.memorySubtractAt(index);
    _refresh(refreshMemory: true);
  }

  void memoryClearAt(int index) {
    _service.memoryClearAt(index);
    _refresh(refreshMemory: true);
  }

  // 历史记录操作
  void loadHistoryAt(int engineIndex) {
    _service.loadHistoryAt(engineIndex);
    _refresh(refreshHistory: true);
  }

  void removeHistoryAt(int engineIndex) {
    _service.removeHistoryAt(engineIndex);
    _refresh(refreshHistory: true);
  }

  void clearHistory() {
    _service.clearHistory();
    _refresh(refreshHistory: true);
  }

  // 剪贴板复制/粘贴
  Future<void> copyToClipboard([String? overrideValue]) async {
    final text = PasteParser.cleanForCopy(
      overrideValue ?? _display,
      isProgrammer: _currentMode == CalculatorMode.programmer,
    );
    await Clipboard.setData(ClipboardData(text: text));
  }

  Future<void> pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = data?.text?.trim();
    if (raw == null || raw.isEmpty) return;
    pasteText(raw);
  }

  /// 将文本内容按微软计算器逻辑校验并输入引擎（支持表达式、科学计数法、进制前缀/后缀与字长校验）
  ///
  /// 非法粘贴会调用引擎 [CalculatorService.displayPasteError] 显示“无效输入”错误态。
  bool pasteText(String text) {
    final commands = PasteParser.parseCalculatorText(
      text,
      mode: _currentMode,
      radix: _selectedRadix,
      wordSize: _wordSize,
      decimalSeparator: _service.getDecimalSeparator(),
    );
    if (commands == null || commands.isEmpty) {
      _service.displayPasteError();
      _refresh();
      return false;
    }

    if (_hasError) {
      _service.sendCommand(CMD_CLEAR);
    }
    for (final cmd in commands) {
      _service.sendCommand(cmd);
    }
    _refresh(refreshHistory: commands.contains(CMD_EQUALS));
    return true;
  }

  @override
  Future<void> dispose() async {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }
}
