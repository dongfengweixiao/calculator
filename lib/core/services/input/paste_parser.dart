import 'package:wincalc_engine/wincalc_engine.dart';

import '../../../features/calculators/radix_types.dart';
import '../calculator_service.dart';

/// 剪贴板粘贴文本解析器（对标微软计算器 CopyPasteManager）
///
/// 负责在将剪贴板内容输入计算引擎之前进行严格格式校验并转换为命令序列：
/// - 粘贴前自动前置 [CMD_CENTR] 清除当前输入，避免与旧数字拼接
/// - 完整支持科学计数法（如 `-1.5e-3`、`2.4E+10`）
/// - 程序员模式支持进制前缀（`0x`/`0b`/`0o`/`0n`）与数字分隔符（`_`/`'`）
/// - 遇到非法文本返回 `null`，不破坏当前计算器显示
class PasteParser {
  PasteParser._();

  static const int maxPasteLength = 512;

  static final RegExp _decimalOrSciRegex = RegExp(
    r'^([+-])?(\d+(?:\.\d*)?|\.\d+)(?:[eE]([+-])?(\d{1,4}))?$',
  );

  static const _hexCommands = {
    'A': CMD_A,
    'B': CMD_B,
    'C': CMD_C,
    'D': CMD_D,
    'E': CMD_E,
    'F': CMD_F,
  };

  /// 解析计算器粘贴文本为引擎命令序列；若文本不合法则返回 `null`。
  static List<int>? parseCalculatorText(
    String raw, {
    required CalculatorMode mode,
    RadixType radix = RadixType.dec,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.length > maxPasteLength) return null;

    if (mode == CalculatorMode.programmer) {
      return _parseProgrammer(trimmed, radix);
    }
    return _parseStandardOrScientific(trimmed, mode);
  }

  static List<int>? _parseProgrammer(String raw, RadixType radix) {
    // 去除空格、逗号、下划线、单引号与末尾等号
    var cleaned = raw
        .replaceAll(RegExp(r"[\s,_'`]"), '')
        .replaceFirst(RegExp(r'=$'), '');
    if (cleaned.isEmpty) return null;

    var isNegative = false;
    if (cleaned.startsWith('-')) {
      isNegative = true;
      cleaned = cleaned.substring(1);
    } else if (cleaned.startsWith('+')) {
      cleaned = cleaned.substring(1);
    }
    if (cleaned.isEmpty) return null;

    // 校验并剥离可选进制前缀
    final lower = cleaned.toLowerCase();
    if (lower.startsWith('0x')) {
      if (radix != RadixType.hex) return null;
      cleaned = cleaned.substring(2);
    } else if (lower.startsWith('0b')) {
      if (radix != RadixType.bin) return null;
      cleaned = cleaned.substring(2);
    } else if (lower.startsWith('0o') || lower.startsWith('0t')) {
      if (radix != RadixType.oct) return null;
      cleaned = cleaned.substring(2);
    } else if (lower.startsWith('0n')) {
      if (radix != RadixType.dec) return null;
      cleaned = cleaned.substring(2);
    }

    if (cleaned.isEmpty) return null;

    final commands = <int>[CMD_CENTR];
    for (int i = 0; i < cleaned.length; i++) {
      final ch = cleaned[i].toUpperCase();
      final code = ch.codeUnitAt(0);
      if (code >= 48 && code <= 57) {
        final d = code - 48;
        if (radix == RadixType.bin && d > 1) return null;
        if (radix == RadixType.oct && d > 7) return null;
        commands.add(CMD_0 + d);
      } else if (radix == RadixType.hex && _hexCommands.containsKey(ch)) {
        commands.add(_hexCommands[ch]!);
      } else {
        return null;
      }
    }

    if (isNegative) {
      commands.add(CMD_NEGATE);
    }
    return commands;
  }

  static List<int>? _parseStandardOrScientific(
    String raw,
    CalculatorMode mode,
  ) {
    // 去除空白、千分位逗号、正负号统一（Unicode 负号 U+2212 -> '-'）与末尾等号
    final normalized = raw
        .replaceAll('\u2212', '-')
        .replaceAll(RegExp(r'[\s,]'), '')
        .replaceFirst(RegExp(r'=$'), '');
    if (normalized.isEmpty) return null;

    final match = _decimalOrSciRegex.firstMatch(normalized);
    if (match == null) return null;

    final mantissaSign = match.group(1);
    final mantissa = match.group(2)!;
    final expSign = match.group(3);
    final expDigits = match.group(4);

    // 标准模式引擎在部分实现下不直接接受 CMD_EXP，这里统一校验并转换
    if (expDigits != null && mode == CalculatorMode.standard) {
      final expanded = _tryExpandScientificToPlainDecimal(
        mantissa: mantissa,
        mantissaNeg: mantissaSign == '-',
        expValue: (expSign == '-' ? -1 : 1) * int.parse(expDigits),
      );
      if (expanded != null) {
        return _commandsForPlainDecimal(expanded);
      }
    }

    final commands = <int>[CMD_CENTR];
    _appendDecimalCommands(commands, mantissa);
    if (mantissaSign == '-') {
      commands.add(CMD_NEGATE);
    }

    if (expDigits != null) {
      commands.add(CMD_EXP);
      if (expSign == '-') {
        commands.add(CMD_NEGATE);
      }
      for (int i = 0; i < expDigits.length; i++) {
        commands.add(CMD_0 + (expDigits.codeUnitAt(i) - 48));
      }
    }

    return commands;
  }

  static List<int> _commandsForPlainDecimal(String plain) {
    final isNeg = plain.startsWith('-');
    final body = isNeg ? plain.substring(1) : plain;
    final commands = <int>[CMD_CENTR];
    _appendDecimalCommands(commands, body);
    if (isNeg) commands.add(CMD_NEGATE);
    return commands;
  }

  static void _appendDecimalCommands(List<int> commands, String unsigned) {
    for (int i = 0; i < unsigned.length; i++) {
      final ch = unsigned[i];
      if (ch == '.') {
        commands.add(CMD_DECIMAL);
      } else {
        commands.add(CMD_0 + (ch.codeUnitAt(0) - 48));
      }
    }
  }

  /// 将标准模式精度范围内的小规模科学计数法展开为普通小数（如 1.5e-3 -> 0.0015）
  static String? _tryExpandScientificToPlainDecimal({
    required String mantissa,
    required bool mantissaNeg,
    required int expValue,
  }) {
    if (expValue.abs() > 15) return null;

    final parts = mantissa.split('.');
    final intPart = parts[0];
    final fracPart = parts.length > 1 ? parts[1] : '';
    final allDigits = '$intPart$fracPart';
    final decimalPos = intPart.length + expValue;

    String result;
    if (decimalPos <= 0) {
      result = '0.${'0' * (-decimalPos)}$allDigits';
    } else if (decimalPos >= allDigits.length) {
      result = '$allDigits${'0' * (decimalPos - allDigits.length)}';
    } else {
      result =
          '${allDigits.substring(0, decimalPos)}.${allDigits.substring(decimalPos)}';
    }

    // 去除多余尾随 0
    if (result.contains('.')) {
      result = result.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    }
    // 去除多余前导 0
    result = result.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (result.isEmpty) result = '0';

    // 标准模式最多 16 位有效数字
    final digitCount = result.replaceAll('.', '').length;
    if (digitCount > 16) return null;

    return mantissaNeg && result != '0' ? '-$result' : result;
  }
}
