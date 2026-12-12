import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

import '../../../../app/view/routing_manager.dart';
import '../../../../common/page_ids.dart';
import '../../../../features/calculators/calculator_model.dart';
import '../../../../features/calculators/radix_types.dart';
import '../../../../features/calculators/trig_types.dart';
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

/// 计算器键盘快捷键处理器（页面上下文感知，对标微软计算器 KeyboardShortcutManager）
class KeyboardHandler {
  /// 当前活跃的单位换算器页面委托
  static UnitConverterKeyboardDelegate? activeConverterDelegate;

  final List<HotKey> _registeredHotKeys = [];

  CalculatorModel get _model => di<CalculatorModel>();
  String? get _currentPageId => di<RoutingManager>().selectedPageId;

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

  /// 生成并注册所有热键绑定
  Future<void> registerAll() async {
    await hotKeyManager.unregisterAll();
    _registeredHotKeys.clear();

    final bindings = <HotKey, VoidCallback>{};
    bindings.addAll(_getDigitKeys());
    bindings.addAll(_getOperatorKeys());
    bindings.addAll(_getFunctionKeys());
    bindings.addAll(_getScientificAndProgrammerKeys());
    bindings.addAll(_getCommonShortcuts());

    for (final entry in bindings.entries) {
      await hotKeyManager.register(
        entry.key,
        keyDownHandler: (_) => entry.value(),
      );
      _registeredHotKeys.add(entry.key);
    }

    debugPrint(
      '[KeyboardHandler] Registered ${_registeredHotKeys.length} hotkeys',
    );
  }

  /// 注销所有热键
  Future<void> unregisterAll() async {
    for (final hotKey in _registeredHotKeys) {
      await hotKeyManager.unregister(hotKey);
    }
    debugPrint(
      '[KeyboardHandler] Unregistered ${_registeredHotKeys.length} hotkeys',
    );
    _registeredHotKeys.clear();
  }

  void _calcOnly(VoidCallback action) {
    if (_isOnCalculatorPage) action();
  }

  // ============================================================
  // 数字键 (0-9 + Numpad)
  // ============================================================

  Map<HotKey, VoidCallback> _getDigitKeys() {
    final bindings = <HotKey, VoidCallback>{};

    for (int i = 0; i <= 9; i++) {
      final digit = i;
      void handleDigit() {
        if (_isOnConverterPage) {
          activeConverterDelegate?.onConverterDigit(digit);
        } else if (_isOnCalculatorPage) {
          if (_model.currentMode == CalculatorMode.programmer) {
            if (_model.selectedRadix == RadixType.bin && digit > 1) return;
            if (_model.selectedRadix == RadixType.oct && digit > 7) return;
          }
          _model.inputDigit(digit);
        }
      }

      bindings[HotKey(
        key: _getDigitKey(digit),
        identifier: 'digit_$digit',
        scope: HotKeyScope.inapp,
      )] = handleDigit;
      bindings[HotKey(
        key: _getNumpadKey(digit),
        identifier: 'numpad_$digit',
        scope: HotKeyScope.inapp,
      )] = handleDigit;
    }

    return bindings;
  }

  // ============================================================
  // 运算符键 (+, -, *, /, Enter, =, %, (, ))
  // ============================================================

  Map<HotKey, VoidCallback> _getOperatorKeys() {
    final bindings = <HotKey, VoidCallback>{};

    bindings[HotKey(
      key: PhysicalKeyboardKey.numpadAdd,
      identifier: 'numpad_add',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(_model.add);

    bindings[HotKey(
      key: PhysicalKeyboardKey.equal,
      modifiers: [HotKeyModifier.shift],
      identifier: 'shift_equal_add',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(_model.add);

    bindings[HotKey(
      key: PhysicalKeyboardKey.minus,
      identifier: 'minus',
      scope: HotKeyScope.inapp,
    )] = () {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterNegate();
      } else {
        _calcOnly(_model.subtract);
      }
    };

    bindings[HotKey(
      key: PhysicalKeyboardKey.numpadSubtract,
      identifier: 'numpad_subtract',
      scope: HotKeyScope.inapp,
    )] = () {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterNegate();
      } else {
        _calcOnly(_model.subtract);
      }
    };

    bindings[HotKey(
      key: PhysicalKeyboardKey.numpadMultiply,
      identifier: 'numpad_multiply',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(_model.multiply);

    bindings[HotKey(
      key: PhysicalKeyboardKey.digit8,
      modifiers: [HotKeyModifier.shift],
      identifier: 'shift_multiply',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(_model.multiply);

    bindings[HotKey(
      key: PhysicalKeyboardKey.slash,
      identifier: 'slash',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(_model.divide);

    bindings[HotKey(
      key: PhysicalKeyboardKey.numpadDivide,
      identifier: 'numpad_divide',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(_model.divide);

    bindings[HotKey(
      key: PhysicalKeyboardKey.enter,
      identifier: 'enter',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(_model.equals);

    bindings[HotKey(
      key: PhysicalKeyboardKey.numpadEnter,
      identifier: 'numpad_enter',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(_model.equals);

    bindings[HotKey(
      key: PhysicalKeyboardKey.equal,
      identifier: 'equal',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(_model.equals);

    bindings[HotKey(
      key: PhysicalKeyboardKey.digit5,
      modifiers: [HotKeyModifier.shift],
      identifier: 'shift_percent',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.standard) {
        _model.percent();
      } else {
        _model.mod();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.digit9,
      modifiers: [HotKeyModifier.shift],
      identifier: 'open_paren',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode != CalculatorMode.standard) {
        _model.openParen();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.digit0,
      modifiers: [HotKeyModifier.shift],
      identifier: 'close_paren',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode != CalculatorMode.standard) {
        _model.closeParen();
      }
    });

    return bindings;
  }

  // ============================================================
  // 功能键 (Escape, Delete, Backspace, ., F9)
  // ============================================================

  Map<HotKey, VoidCallback> _getFunctionKeys() {
    final bindings = <HotKey, VoidCallback>{};

    bindings[HotKey(
      key: PhysicalKeyboardKey.escape,
      identifier: 'escape_clear',
      scope: HotKeyScope.inapp,
    )] = () {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterClear();
      } else {
        _calcOnly(_model.clear);
      }
    };

    bindings[HotKey(
      key: PhysicalKeyboardKey.delete,
      identifier: 'delete_clear_entry',
      scope: HotKeyScope.inapp,
    )] = () {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterClear();
      } else {
        _calcOnly(_model.clearEntry);
      }
    };

    bindings[HotKey(
      key: PhysicalKeyboardKey.backspace,
      identifier: 'backspace',
      scope: HotKeyScope.inapp,
    )] = () {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterBackspace();
      } else {
        _calcOnly(_model.backspace);
      }
    };

    void handleDecimal() {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterDecimal();
      } else if (_isOnCalculatorPage &&
          _model.currentMode != CalculatorMode.programmer) {
        _model.inputDecimal();
      }
    }

    bindings[HotKey(
      key: PhysicalKeyboardKey.period,
      identifier: 'period',
      scope: HotKeyScope.inapp,
    )] = handleDecimal;

    bindings[HotKey(
      key: PhysicalKeyboardKey.numpadDecimal,
      identifier: 'numpad_decimal',
      scope: HotKeyScope.inapp,
    )] = handleDecimal;

    bindings[HotKey(
      key: PhysicalKeyboardKey.f9,
      identifier: 'f9_negate',
      scope: HotKeyScope.inapp,
    )] = () {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterNegate();
      } else {
        _calcOnly(_model.inputNegate);
      }
    };

    return bindings;
  }

  // ============================================================
  // 科学 & 程序员专用快捷键
  // ============================================================

  Map<HotKey, VoidCallback> _getScientificAndProgrammerKeys() {
    final bindings = <HotKey, VoidCallback>{};

    // 十六进制 A-F (仅程序员 HEX 模式)
    final hexKeys = {
      'A': PhysicalKeyboardKey.keyA,
      'B': PhysicalKeyboardKey.keyB,
      'C': PhysicalKeyboardKey.keyC,
      'D': PhysicalKeyboardKey.keyD,
      'E': PhysicalKeyboardKey.keyE,
      'F': PhysicalKeyboardKey.keyF,
    };
    for (final entry in hexKeys.entries) {
      bindings[HotKey(
        key: entry.value,
        identifier: 'hex_${entry.key.toLowerCase()}',
        scope: HotKeyScope.inapp,
      )] = () => _calcOnly(() {
        if (_model.currentMode == CalculatorMode.programmer &&
            _model.selectedRadix == RadixType.hex) {
          _model.inputHex(entry.key);
        } else if (entry.key == 'E' &&
            _model.currentMode == CalculatorMode.scientific) {
          _model.exp();
        }
      });
    }

    // 程序员进制切换 F5/F6/F7/F8
    bindings[HotKey(
      key: PhysicalKeyboardKey.f5,
      identifier: 'f5_hex',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.programmer) {
        _model.setRadix(RadixType.hex);
      }
    });
    bindings[HotKey(
      key: PhysicalKeyboardKey.f6,
      identifier: 'f6_dec',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.programmer) {
        _model.setRadix(RadixType.dec);
      }
    });
    bindings[HotKey(
      key: PhysicalKeyboardKey.f7,
      identifier: 'f7_oct',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.programmer) {
        _model.setRadix(RadixType.oct);
      }
    });
    bindings[HotKey(
      key: PhysicalKeyboardKey.f8,
      identifier: 'f8_bin',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.programmer) {
        _model.setRadix(RadixType.bin);
      }
    });

    // 科学模式快捷键
    bindings[HotKey(
      key: PhysicalKeyboardKey.keyQ,
      identifier: 'key_q_square',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode != CalculatorMode.programmer) {
        _model.square();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyP,
      identifier: 'key_p_pi',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.scientific) {
        _model.pi();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyL,
      identifier: 'key_l_log',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.scientific) {
        _model.log();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyN,
      identifier: 'key_n_ln',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.scientific) {
        _model.ln();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyV,
      identifier: 'key_v_fe',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.scientific) {
        _model.ftoE();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.digit1,
      modifiers: [HotKeyModifier.shift],
      identifier: 'shift_1_factorial',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.scientific) {
        _model.factorial();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.digit6,
      modifiers: [HotKeyModifier.shift],
      identifier: 'shift_6_power_or_xor',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.scientific) {
        _model.power();
      } else if (_model.currentMode == CalculatorMode.programmer) {
        _model.xor();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.digit7,
      modifiers: [HotKeyModifier.shift],
      identifier: 'shift_7_and',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.programmer) {
        _model.and();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.backslash,
      modifiers: [HotKeyModifier.shift],
      identifier: 'shift_backslash_or_abs',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.programmer) {
        _model.or();
      } else if (_model.currentMode == CalculatorMode.scientific) {
        _model.abs();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.backquote,
      modifiers: [HotKeyModifier.shift],
      identifier: 'tilde_not',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.programmer) {
        _model.not();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.comma,
      modifiers: [HotKeyModifier.shift],
      identifier: 'lt_lsh',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.programmer) {
        _model.shiftLeft();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.period,
      modifiers: [HotKeyModifier.shift],
      identifier: 'gt_rsh',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.programmer) {
        _model.shiftRight();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyS,
      identifier: 'key_s_sin',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.scientific) {
        _model.sendTrigFunction(TrigFunction.sin);
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyO,
      identifier: 'key_o_cos',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.scientific) {
        _model.sendTrigFunction(TrigFunction.cos);
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyT,
      identifier: 'key_t_tan',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode == CalculatorMode.scientific) {
        _model.sendTrigFunction(TrigFunction.tan);
      }
    });

    return bindings;
  }

  // ============================================================
  // 常用快捷键 (函数、剪贴板、历史、置顶、内存操作、模式切换)
  // ============================================================

  Map<HotKey, VoidCallback> _getCommonShortcuts() {
    final bindings = <HotKey, VoidCallback>{};

    // 倒数 (1/x) & 平方根
    bindings[HotKey(
      key: PhysicalKeyboardKey.keyR,
      identifier: 'key_r_reciprocal',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode != CalculatorMode.programmer) {
        _model.reciprocal();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.digit2,
      modifiers: [HotKeyModifier.shift],
      identifier: 'shift_2_square_root',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode != CalculatorMode.programmer) {
        _model.squareRoot();
      }
    });

    // 复制 / 粘贴
    bindings[HotKey(
      key: PhysicalKeyboardKey.keyC,
      modifiers: [HotKeyModifier.control],
      identifier: 'ctrl_c_copy',
      scope: HotKeyScope.inapp,
    )] = () {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterCopy();
      } else if (_isOnCalculatorPage) {
        _model.copyToClipboard();
      }
    };

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyV,
      modifiers: [HotKeyModifier.control],
      identifier: 'ctrl_v_paste',
      scope: HotKeyScope.inapp,
    )] = () {
      if (_isOnConverterPage) {
        activeConverterDelegate?.onConverterPaste();
      } else if (_isOnCalculatorPage) {
        _model.pasteFromClipboard();
      }
    };

    // 历史记录面板切换 & 清空
    bindings[HotKey(
      key: PhysicalKeyboardKey.keyH,
      modifiers: [HotKeyModifier.control],
      identifier: 'ctrl_h_history',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      _model.onToggleHistoryPanel?.call();
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyD,
      modifiers: [HotKeyModifier.control, HotKeyModifier.shift],
      identifier: 'ctrl_shift_d_clear_history',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(_model.clearHistory);

    // 置顶快捷键 (Alt+Up 进入, Alt+Down 退出)
    bindings[HotKey(
      key: PhysicalKeyboardKey.arrowUp,
      modifiers: [HotKeyModifier.alt],
      identifier: 'alt_up_keep_on_top',
      scope: HotKeyScope.inapp,
    )] = () {
      if (_currentPageId == PageIDs.standard) {
        _model.setAlwaysOnTop(true);
      }
    };

    bindings[HotKey(
      key: PhysicalKeyboardKey.arrowDown,
      modifiers: [HotKeyModifier.alt],
      identifier: 'alt_down_exit_top',
      scope: HotKeyScope.inapp,
    )] = () {
      if (_model.isAlwaysOnTop) {
        _model.setAlwaysOnTop(false);
      }
    };

    // 内存操作
    bindings[HotKey(
      key: PhysicalKeyboardKey.keyM,
      modifiers: [HotKeyModifier.control],
      identifier: 'ctrl_m_memory_store',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(_model.memoryStore);

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyP,
      modifiers: [HotKeyModifier.control],
      identifier: 'ctrl_p_memory_add',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode != CalculatorMode.programmer) {
        _model.memoryAdd();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyQ,
      modifiers: [HotKeyModifier.control],
      identifier: 'ctrl_q_memory_subtract',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode != CalculatorMode.programmer) {
        _model.memorySubtract();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyR,
      modifiers: [HotKeyModifier.control],
      identifier: 'ctrl_r_memory_recall',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode != CalculatorMode.programmer) {
        _model.memoryRecall();
      }
    });

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyL,
      modifiers: [HotKeyModifier.control],
      identifier: 'ctrl_l_memory_clear',
      scope: HotKeyScope.inapp,
    )] = () => _calcOnly(() {
      if (_model.currentMode != CalculatorMode.programmer) {
        _model.memoryClear();
      }
    });

    // 模式切换 (Alt+1/2/3/4 & Ctrl+E)
    bindings[HotKey(
      key: PhysicalKeyboardKey.digit1,
      modifiers: [HotKeyModifier.alt],
      identifier: 'alt_1_standard_mode',
      scope: HotKeyScope.inapp,
    )] = () => _navigateTo(PageIDs.standard);

    bindings[HotKey(
      key: PhysicalKeyboardKey.digit2,
      modifiers: [HotKeyModifier.alt],
      identifier: 'alt_2_scientific_mode',
      scope: HotKeyScope.inapp,
    )] = () => _navigateTo(PageIDs.scientific);

    bindings[HotKey(
      key: PhysicalKeyboardKey.digit3,
      modifiers: [HotKeyModifier.alt],
      identifier: 'alt_3_programmer_mode',
      scope: HotKeyScope.inapp,
    )] = () => _navigateTo(PageIDs.programmer);

    bindings[HotKey(
      key: PhysicalKeyboardKey.digit4,
      modifiers: [HotKeyModifier.alt],
      identifier: 'alt_4_date_mode',
      scope: HotKeyScope.inapp,
    )] = () => _navigateTo(PageIDs.dateCalculation);

    bindings[HotKey(
      key: PhysicalKeyboardKey.keyE,
      modifiers: [HotKeyModifier.control],
      identifier: 'ctrl_e_date_mode',
      scope: HotKeyScope.inapp,
    )] = () => _navigateTo(PageIDs.dateCalculation);

    return bindings;
  }

  // ============================================================
  // 辅助方法
  // ============================================================

  void _navigateTo(String pageId) {
    di<RoutingManager>().push(pageId: pageId);
  }

  PhysicalKeyboardKey _getDigitKey(int digit) {
    return switch (digit) {
      0 => PhysicalKeyboardKey.digit0,
      1 => PhysicalKeyboardKey.digit1,
      2 => PhysicalKeyboardKey.digit2,
      3 => PhysicalKeyboardKey.digit3,
      4 => PhysicalKeyboardKey.digit4,
      5 => PhysicalKeyboardKey.digit5,
      6 => PhysicalKeyboardKey.digit6,
      7 => PhysicalKeyboardKey.digit7,
      8 => PhysicalKeyboardKey.digit8,
      9 => PhysicalKeyboardKey.digit9,
      _ => PhysicalKeyboardKey.digit0,
    };
  }

  PhysicalKeyboardKey _getNumpadKey(int digit) {
    return switch (digit) {
      0 => PhysicalKeyboardKey.numpad0,
      1 => PhysicalKeyboardKey.numpad1,
      2 => PhysicalKeyboardKey.numpad2,
      3 => PhysicalKeyboardKey.numpad3,
      4 => PhysicalKeyboardKey.numpad4,
      5 => PhysicalKeyboardKey.numpad5,
      6 => PhysicalKeyboardKey.numpad6,
      7 => PhysicalKeyboardKey.numpad7,
      8 => PhysicalKeyboardKey.numpad8,
      9 => PhysicalKeyboardKey.numpad9,
      _ => PhysicalKeyboardKey.numpad0,
    };
  }
}
