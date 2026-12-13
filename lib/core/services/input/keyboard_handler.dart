import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_it/flutter_it.dart';

import '../../../app/view/routing_manager.dart';
import '../../../common/page_ids.dart';
import '../../../common/view/global_keys.dart';
import '../../../extensions/target_platform_x.dart';
import '../../../features/calculators/calculator_model.dart';
import '../../../features/calculators/radix_types.dart';
import '../../../features/calculators/trig_types.dart';
import '../../../features/calculators/word_size_types.dart';
import '../../../features/date_calculation/date_calculation_page.dart';
import '../calculator_service.dart';

/// 单位换算器键盘输入委托接口
abstract interface class UnitConverterKeyboardDelegate {
  void onConverterDigit(int digit);
  void onConverterDecimal();
  void onConverterNegate();
  void onConverterClear();
  void onConverterBackspace();
  void onConverterCopy();
  void onConverterPaste();
}

/// 跟踪根 Navigator 上打开的模态弹层数量（Dialog / Flyout / Dropdown / Menu）
///
/// 当存在任意 PopupRoute 时暂停计算器快捷键，对标微软计算器 `HonorShortcuts(false)`。
class PopupRouteTracker extends NavigatorObserver {
  int _popupCount = 0;

  bool get hasOpenPopup => _popupCount > 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) {
      _popupCount++;
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute && _popupCount > 0) {
      _popupCount--;
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute && _popupCount > 0) {
      _popupCount--;
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute is PopupRoute && _popupCount > 0) {
      _popupCount--;
    }
    if (newRoute is PopupRoute) {
      _popupCount++;
    }
  }
}

/// 基于 Flutter 原生 HardwareKeyboard 与焦点上下文的计算器键盘快捷键处理器
///
/// 相比旧版 hotkey_manager：
/// - 基于 [KeyEvent.character] 与 [LogicalKeyboardKey]，兼容全球任意键盘布局
/// - 弹窗/浮层/抽屉打开或文本输入框获得焦点时自动暂停，不再穿透
/// - 按平台区分 macOS Cmd 与 Windows/Linux Ctrl
/// - 置顶模式下自动禁用历史/记忆快捷键
class KeyboardHandler {
  KeyboardHandler({
    CalculatorModel Function()? modelProvider,
    String? Function()? pageIdProvider,
    void Function(String pageId)? navigateTo,
    bool Function()? isPopupOpenProvider,
    bool Function()? isDrawerOpenProvider,
    bool Function()? isEditableFocusedProvider,
    VoidCallback? Function()? overlayDismissProvider,
    bool? useMetaModifier,
  }) : _modelProvider = modelProvider ?? (() => di<CalculatorModel>()),
       _pageIdProvider =
           pageIdProvider ?? (() => di<RoutingManager>().selectedPageId),
       _navigateTo =
           navigateTo ?? ((pageId) => di<RoutingManager>().push(pageId: pageId)),
       _isPopupOpenProvider =
           isPopupOpenProvider ?? (() => popupRouteTracker.hasOpenPopup),
       _isDrawerOpenProvider = isDrawerOpenProvider ?? _defaultIsDrawerOpen,
       _isEditableFocusedProvider =
           isEditableFocusedProvider ?? _defaultIsEditableFocused,
       _overlayDismissProvider =
           overlayDismissProvider ?? (() => activeOverlayDismissCallback),
       _useMetaModifier = useMetaModifier ?? isMacOS;

  /// 全局根 Navigator 弹层跟踪器（需挂载到 MaterialApp.navigatorObservers）
  static final PopupRouteTracker popupRouteTracker = PopupRouteTracker();

  /// 活跃的单位换算器委托栈（避免页面过渡时旧页面 dispose 清除新页面委托）
  static final List<UnitConverterKeyboardDelegate> _converterDelegates = [];

  static UnitConverterKeyboardDelegate? get activeConverterDelegate =>
      _converterDelegates.isEmpty ? null : _converterDelegates.last;

  static void attachConverter(UnitConverterKeyboardDelegate delegate) {
    _converterDelegates.remove(delegate);
    _converterDelegates.add(delegate);
  }

  static void detachConverter(UnitConverterKeyboardDelegate delegate) {
    _converterDelegates.remove(delegate);
  }

  /// 活跃的页面内覆盖层关闭回调栈（例如窄屏历史/记忆底部覆盖层）
  static final List<VoidCallback> _overlayDismissCallbacks = [];

  static VoidCallback? get activeOverlayDismissCallback =>
      _overlayDismissCallbacks.isEmpty ? null : _overlayDismissCallbacks.last;

  static void attachOverlayDismiss(VoidCallback callback) {
    _overlayDismissCallbacks.remove(callback);
    _overlayDismissCallbacks.add(callback);
  }

  static void detachOverlayDismiss(VoidCallback callback) {
    _overlayDismissCallbacks.remove(callback);
  }

  final CalculatorModel Function() _modelProvider;
  final String? Function() _pageIdProvider;
  final void Function(String pageId) _navigateTo;
  final bool Function() _isPopupOpenProvider;
  final bool Function() _isDrawerOpenProvider;
  final bool Function() _isEditableFocusedProvider;
  final VoidCallback? Function() _overlayDismissProvider;
  final bool _useMetaModifier;

  bool _attached = false;

  CalculatorModel get _model => _modelProvider();
  String? get _currentPageId => _pageIdProvider();

  bool get _isOnCalculatorPage {
    final id = _currentPageId;
    return id == PageIDs.standard ||
        id == PageIDs.scientific ||
        id == PageIDs.programmer;
  }

  bool get _isOnConverterPage {
    final id = _currentPageId;
    return id != null && PageIDs.converters.contains(id);
  }

  bool get _isOnDatePage => _currentPageId == PageIDs.dateCalculation;

  static bool _defaultIsDrawerOpen() {
    final state = masterScaffoldKey.currentState;
    if (state == null) return false;
    return state.isDrawerOpen || state.isEndDrawerOpen;
  }

  static bool _defaultIsEditableFocused() {
    final primary = FocusManager.instance.primaryFocus;
    final ctx = primary?.context;
    if (ctx == null) return false;
    if (ctx.widget is EditableText) return true;
    return ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  /// 注册 Flutter 键盘事件监听
  void attach() {
    if (_attached) return;
    HardwareKeyboard.instance.addHandler(handleKeyEvent);
    _attached = true;
  }

  /// 注销 Flutter 键盘事件监听
  void detach() {
    if (!_attached) return;
    HardwareKeyboard.instance.removeHandler(handleKeyEvent);
    _attached = false;
  }

  /// 处理单个键盘事件，返回 true 表示已消费该事件
  bool handleKeyEvent(
    KeyEvent event, {
    bool? controlPressed,
    bool? metaPressed,
    bool? shiftPressed,
    bool? altPressed,
  }) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return false;
    }

    // 弹层、抽屉或文本输入框激活时不拦截快捷键
    if (_isPopupOpenProvider() ||
        _isDrawerOpenProvider() ||
        _isEditableFocusedProvider()) {
      return false;
    }

    // 窄屏历史/记忆覆盖层激活时：Esc 关闭覆盖层，其它计算器快捷键一律阻断不穿透
    final dismissOverlay = _overlayDismissProvider();
    if (dismissOverlay != null) {
      if (event.logicalKey == LogicalKeyboardKey.escape) {
        dismissOverlay();
      }
      return true;
    }

    final hw = HardwareKeyboard.instance;
    final isCtrl = controlPressed ?? hw.isControlPressed;
    final isMeta = metaPressed ?? hw.isMetaPressed;
    final isShift = shiftPressed ?? hw.isShiftPressed;
    final isAlt = altPressed ?? hw.isAltPressed;
    final isPrimaryMod = _useMetaModifier ? isMeta : isCtrl;

    final key = event.logicalKey;

    // 1. Alt 组合键（置顶与模式切换）
    if (isAlt && !isCtrl && !isMeta && !isShift) {
      return _handleAltShortcut(key);
    }

    // 2. Ctrl / Cmd 组合键（复制/粘贴/历史/记忆/日期模式/双曲三角函数）
    if (isPrimaryMod && !isAlt) {
      return _handlePrimaryModifierShortcut(key, isShift: isShift);
    }

    // 3. 含其它系统修饰键时不处理
    if (isCtrl || isMeta || isAlt) {
      return false;
    }

    // 4. 特殊功能键与小键盘键（与键盘布局无关）
    if (_handleLogicalSpecialKey(key, isShift: isShift)) {
      return true;
    }

    // 5. 字符键（基于 KeyEvent.character 兼容所有非美式键盘布局）
    final ch = event.character;
    if (ch != null && ch.isNotEmpty) {
      return _handleCharacter(ch, isShift: isShift);
    }

    return false;
  }

  bool _handleAltShortcut(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.arrowUp) {
      if (_currentPageId == PageIDs.standard) {
        _model.setAlwaysOnTop(true);
        return true;
      }
      return false;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      if (_model.isAlwaysOnTop) {
        _model.setAlwaysOnTop(false);
        return true;
      }
      return false;
    }
    // 对标微软计算器：置顶模式下屏蔽 Alt+1..4 模式切换
    if (_model.isAlwaysOnTop) return false;

    if (key == LogicalKeyboardKey.digit1) {
      _navigateTo(PageIDs.standard);
      return true;
    }
    if (key == LogicalKeyboardKey.digit2) {
      _navigateTo(PageIDs.scientific);
      return true;
    }
    if (key == LogicalKeyboardKey.digit3) {
      _navigateTo(PageIDs.programmer);
      return true;
    }
    if (key == LogicalKeyboardKey.digit4) {
      _navigateTo(PageIDs.dateCalculation);
      return true;
    }
    return false;
  }

  bool _handlePrimaryModifierShortcut(
    LogicalKeyboardKey key, {
    required bool isShift,
  }) {
    // Ctrl+C / Cmd+C / Ctrl+Insert 复制
    if (!isShift &&
        (key == LogicalKeyboardKey.keyC || key == LogicalKeyboardKey.insert)) {
      if (_isOnDatePage) {
        DateCalculationPage.activeCopyCallback?.call();
        return true;
      }
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterCopy();
        return true;
      }
      if (_isOnCalculatorPage) {
        _model.copyToClipboard();
        return true;
      }
      return false;
    }

    // Ctrl+V / Cmd+V 粘贴
    if (!isShift && key == LogicalKeyboardKey.keyV) {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterPaste();
        return true;
      }
      if (_isOnCalculatorPage) {
        _model.pasteFromClipboard();
        return true;
      }
      return false;
    }

    // Ctrl+E 切换到日期计算（置顶模式下禁用）
    if (!isShift && key == LogicalKeyboardKey.keyE) {
      if (_model.isAlwaysOnTop) return false;
      _navigateTo(PageIDs.dateCalculation);
      return true;
    }

    if (!_isOnCalculatorPage) return false;

    final mode = _model.currentMode;

    // 历史快捷键（仅标准/科学且非置顶模式）
    if (mode != CalculatorMode.programmer && !_model.isAlwaysOnTop) {
      if (!isShift && key == LogicalKeyboardKey.keyH) {
        _model.onToggleHistoryPanel?.call();
        return true;
      }
      if (isShift && key == LogicalKeyboardKey.keyD) {
        _model.clearHistory();
        return true;
      }
    }

    // 记忆快捷键（置顶模式下禁用，程序员模式仅允许 Ctrl+M）
    if (!_model.isAlwaysOnTop && !isShift) {
      if (key == LogicalKeyboardKey.keyM) {
        if (!_model.hasError) _model.memoryStore();
        return true;
      }
      if (mode != CalculatorMode.programmer) {
        if (key == LogicalKeyboardKey.keyP) {
          if (!_model.hasError) _model.memoryAdd();
          return true;
        }
        if (key == LogicalKeyboardKey.keyQ) {
          if (!_model.hasError) _model.memorySubtract();
          return true;
        }
        if (key == LogicalKeyboardKey.keyR) {
          if (!_model.hasError && _model.hasMemory) _model.memoryRecall();
          return true;
        }
        if (key == LogicalKeyboardKey.keyL) {
          if (!_model.hasError && _model.hasMemory) _model.memoryClear();
          return true;
        }
      }
    }

    // 科学模式 Ctrl 组合快捷键（双曲三角函数 / 2nd 快捷函数）
    if (mode == CalculatorMode.scientific && !_model.hasError) {
      if (key == LogicalKeyboardKey.keyS) {
        _model.sendTrigFunction(
          isShift ? TrigFunction.invSinh : TrigFunction.sinh,
        );
        return true;
      }
      if (key == LogicalKeyboardKey.keyO) {
        _model.sendTrigFunction(
          isShift ? TrigFunction.invCosh : TrigFunction.cosh,
        );
        return true;
      }
      if (key == LogicalKeyboardKey.keyT) {
        _model.sendTrigFunction(
          isShift ? TrigFunction.invTanh : TrigFunction.tanh,
        );
        return true;
      }
      if (key == LogicalKeyboardKey.keyU) {
        _model.sendTrigFunction(
          isShift ? TrigFunction.invSech : TrigFunction.sech,
        );
        return true;
      }
      if (key == LogicalKeyboardKey.keyI) {
        _model.sendTrigFunction(
          isShift ? TrigFunction.invCsch : TrigFunction.csch,
        );
        return true;
      }
      if (key == LogicalKeyboardKey.keyJ) {
        _model.sendTrigFunction(
          isShift ? TrigFunction.invCoth : TrigFunction.coth,
        );
        return true;
      }
      if (!isShift && key == LogicalKeyboardKey.keyY) {
        _model.yRoot();
        return true;
      }
      if (!isShift && key == LogicalKeyboardKey.keyG) {
        _model.pow10();
        return true;
      }
      if (!isShift && key == LogicalKeyboardKey.keyN) {
        _model.powE();
        return true;
      }
      if (!isShift && key == LogicalKeyboardKey.keyD) {
        _model.degreesFromDms();
        return true;
      }
    }

    return false;
  }

  bool _handleLogicalSpecialKey(
    LogicalKeyboardKey key, {
    required bool isShift,
  }) {
    if (!_isOnCalculatorPage && !_isOnConverterPage) return false;

    // Shift+Insert 粘贴
    if (isShift && key == LogicalKeyboardKey.insert) {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterPaste();
        return true;
      }
      if (_isOnCalculatorPage) {
        _model.pasteFromClipboard();
        return true;
      }
      return false;
    }

    // 通用功能键
    if (key == LogicalKeyboardKey.escape) {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterClear();
      } else {
        _model.clear();
      }
      return true;
    }

    if (key == LogicalKeyboardKey.delete) {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterClear();
      } else {
        _model.clearEntry();
      }
      return true;
    }

    if (key == LogicalKeyboardKey.backspace) {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterBackspace();
      } else {
        _model.backspace();
      }
      return true;
    }

    if (key == LogicalKeyboardKey.f9) {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterNegate();
      } else if (!_model.hasError) {
        _model.inputNegate();
      }
      return true;
    }

    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      if (_isOnCalculatorPage) {
        _model.equals();
        return true;
      }
      return false;
    }

    // 小键盘运算与数字键（某些平台上 event.character 可能为空或不同）
    final numpadDigit = _numpadDigit(key);
    if (numpadDigit != null) {
      _dispatchDigit(numpadDigit);
      return true;
    }

    if (key == LogicalKeyboardKey.numpadDecimal) {
      _dispatchDecimal();
      return true;
    }

    if (key == LogicalKeyboardKey.numpadAdd) {
      if (_isOnCalculatorPage && !_model.hasError) {
        _model.add();
        return true;
      }
      return false;
    }

    if (key == LogicalKeyboardKey.numpadSubtract) {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterNegate();
        return true;
      }
      if (_isOnCalculatorPage && !_model.hasError) {
        _model.subtract();
        return true;
      }
      return false;
    }

    if (key == LogicalKeyboardKey.numpadMultiply) {
      if (_isOnCalculatorPage && !_model.hasError) {
        _model.multiply();
        return true;
      }
      return false;
    }

    if (key == LogicalKeyboardKey.numpadDivide) {
      if (_isOnCalculatorPage && !_model.hasError) {
        _model.divide();
        return true;
      }
      return false;
    }

    if (!_isOnCalculatorPage) return false;

    final mode = _model.currentMode;

    // 程序员模式 F 键：字长（F2/F3/F4/F12）与进制（F5/F6/F7/F8）
    if (mode == CalculatorMode.programmer) {
      if (key == LogicalKeyboardKey.f5) {
        _model.setRadix(RadixType.hex);
        return true;
      }
      if (key == LogicalKeyboardKey.f6) {
        _model.setRadix(RadixType.dec);
        return true;
      }
      if (key == LogicalKeyboardKey.f7) {
        _model.setRadix(RadixType.oct);
        return true;
      }
      if (key == LogicalKeyboardKey.f8) {
        _model.setRadix(RadixType.bin);
        return true;
      }
      if (!_model.hasError) {
        if (key == LogicalKeyboardKey.f2) {
          _model.setWordSize(WordSize.qword);
          return true;
        }
        if (key == LogicalKeyboardKey.f3) {
          _model.setWordSize(WordSize.dword);
          return true;
        }
        if (key == LogicalKeyboardKey.f4) {
          _model.setWordSize(WordSize.word);
          return true;
        }
        if (key == LogicalKeyboardKey.f12) {
          _model.setWordSize(WordSize.byte);
          return true;
        }
      }
    }

    // 科学模式 F3/F4/F5 切换角度单位（对标微软计算器 GRAD/DEG/RAD）
    if (mode == CalculatorMode.scientific && !_model.hasError) {
      if (key == LogicalKeyboardKey.f3) {
        _model.grads();
        return true;
      }
      if (key == LogicalKeyboardKey.f4) {
        _model.degrees();
        return true;
      }
      if (key == LogicalKeyboardKey.f5) {
        _model.radian();
        return true;
      }
    }

    return false;
  }

  bool _handleCharacter(String ch, {required bool isShift}) {
    if (!_isOnCalculatorPage && !_isOnConverterPage) return false;

    // 数字 0-9
    final code = ch.codeUnitAt(0);
    if (ch.length == 1 && code >= 48 && code <= 57) {
      _dispatchDigit(code - 48);
      return true;
    }

    // 小数点
    if (ch == '.') {
      if (_isOnCalculatorPage &&
          _model.currentMode == CalculatorMode.programmer) {
        if (!_model.hasError) _model.nand();
        return true;
      }
      _dispatchDecimal();
      return true;
    }

    // 负号：换算器中作取反，计算器中作减法
    if (ch == '-') {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterNegate();
        return true;
      }
      if (!_model.hasError) _model.subtract();
      return true;
    }

    if (!_isOnCalculatorPage) return false;

    final mode = _model.currentMode;

    // 程序员 HEX 模式 A-F（含错误态下恢复输入）
    final upper = ch.toUpperCase();
    if (mode == CalculatorMode.programmer &&
        _model.selectedRadix == RadixType.hex &&
        ch.length == 1 &&
        upper.codeUnitAt(0) >= 65 &&
        upper.codeUnitAt(0) <= 70) {
      _model.inputHex(upper);
      return true;
    }

    if (ch == '=') {
      _model.equals();
      return true;
    }

    // 其余运算符与函数在错误态下禁止触发
    if (_model.hasError) return false;

    switch (ch) {
      case '+':
        _model.add();
        return true;
      case '*':
        _model.multiply();
        return true;
      case '/':
        _model.divide();
        return true;
      case '%':
        if (mode == CalculatorMode.standard) {
          _model.percent();
        } else {
          _model.mod();
        }
        return true;
      case '(':
        if (mode != CalculatorMode.standard) {
          _model.openParen();
          return true;
        }
        return false;
      case ')':
        if (mode != CalculatorMode.standard) {
          _model.closeParen();
          return true;
        }
        return false;
      case '@':
        if (mode != CalculatorMode.programmer) {
          _model.squareRoot();
          return true;
        }
        return false;
      case '!':
        if (mode == CalculatorMode.scientific) {
          _model.factorial();
          return true;
        }
        return false;
      case '^':
        if (mode == CalculatorMode.scientific) {
          _model.power();
          return true;
        } else if (mode == CalculatorMode.programmer) {
          _model.xor();
          return true;
        }
        return false;
      case '&':
        if (mode == CalculatorMode.programmer) {
          _model.and();
          return true;
        }
        return false;
      case '|':
        if (mode == CalculatorMode.programmer) {
          _model.or();
          return true;
        } else if (mode == CalculatorMode.scientific) {
          _model.abs();
          return true;
        }
        return false;
      case '~':
        if (mode == CalculatorMode.programmer) {
          _model.not();
          return true;
        }
        return false;
      case '\\':
        if (mode == CalculatorMode.programmer) {
          _model.nor();
          return true;
        }
        return false;
      case '<':
        if (mode == CalculatorMode.programmer) {
          _model.shiftLeft();
          return true;
        }
        return false;
      case '>':
        if (mode == CalculatorMode.programmer) {
          _model.shiftRight();
          return true;
        }
        return false;
      case '[':
        if (mode == CalculatorMode.scientific) {
          _model.floor();
          return true;
        }
        return false;
      case ']':
        if (mode == CalculatorMode.scientific) {
          _model.ceil();
          return true;
        }
        return false;
      case '#':
        if (mode == CalculatorMode.scientific) {
          _model.cube();
          return true;
        }
        return false;
    }

    // 字母快捷键（标准 / 科学）
    final lower = ch.toLowerCase();
    if (mode != CalculatorMode.programmer) {
      if (lower == 'q') {
        _model.square();
        return true;
      }
      if (lower == 'r') {
        if (mode == CalculatorMode.scientific && isShift) {
          _model.rand();
        } else {
          _model.reciprocal();
        }
        return true;
      }
    }

    if (mode == CalculatorMode.scientific) {
      switch (lower) {
        case 'e':
          if (isShift) {
            _model.euler();
          } else {
            _model.exp();
          }
          return true;
        case 'x':
          _model.exp();
          return true;
        case 'p':
          _model.pi();
          return true;
        case 'l':
          if (isShift) {
            _model.logBaseY();
          } else {
            _model.log();
          }
          return true;
        case 'n':
          _model.ln();
          return true;
        case 'v':
          _model.ftoE();
          return true;
        case 'y':
          _model.power();
          return true;
        case 'g':
          _model.pow2();
          return true;
        case 'b':
          _model.cubeRoot();
          return true;
        case 'm':
          _model.dms();
          return true;
        case 's':
          _model.sendTrigFunction(
            isShift ? TrigFunction.invSin : TrigFunction.sin,
          );
          return true;
        case 'o':
          _model.sendTrigFunction(
            isShift ? TrigFunction.invCos : TrigFunction.cos,
          );
          return true;
        case 't':
          _model.sendTrigFunction(
            isShift ? TrigFunction.invTan : TrigFunction.tan,
          );
          return true;
        case 'u':
          _model.sendTrigFunction(
            isShift ? TrigFunction.invSec : TrigFunction.sec,
          );
          return true;
        case 'i':
          _model.sendTrigFunction(
            isShift ? TrigFunction.invCsc : TrigFunction.csc,
          );
          return true;
        case 'j':
          _model.sendTrigFunction(
            isShift ? TrigFunction.invCot : TrigFunction.cot,
          );
          return true;
      }
    }

    return false;
  }

  void _dispatchDigit(int digit) {
    if (_isOnConverterPage) {
      activeConverterDelegate?.onConverterDigit(digit);
      return;
    }
    if (_isOnCalculatorPage) {
      if (_model.currentMode == CalculatorMode.programmer) {
        if (_model.selectedRadix == RadixType.bin && digit > 1) return;
        if (_model.selectedRadix == RadixType.oct && digit > 7) return;
      }
      _model.inputDigit(digit);
    }
  }

  void _dispatchDecimal() {
    if (_isOnConverterPage) {
      activeConverterDelegate?.onConverterDecimal();
      return;
    }
    if (_isOnCalculatorPage &&
        _model.currentMode != CalculatorMode.programmer &&
        !_model.hasError) {
      _model.inputDecimal();
    }
  }

  static int? _numpadDigit(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.numpad0) return 0;
    if (key == LogicalKeyboardKey.numpad1) return 1;
    if (key == LogicalKeyboardKey.numpad2) return 2;
    if (key == LogicalKeyboardKey.numpad3) return 3;
    if (key == LogicalKeyboardKey.numpad4) return 4;
    if (key == LogicalKeyboardKey.numpad5) return 5;
    if (key == LogicalKeyboardKey.numpad6) return 6;
    if (key == LogicalKeyboardKey.numpad7) return 7;
    if (key == LogicalKeyboardKey.numpad8) return 8;
    if (key == LogicalKeyboardKey.numpad9) return 9;
    return null;
  }
}
