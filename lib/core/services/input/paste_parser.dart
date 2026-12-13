import 'package:wincalc_engine/wincalc_engine.dart';

import '../../../features/calculators/radix_types.dart';
import '../../../features/calculators/word_size_types.dart';
import '../calculator_service.dart';

/// 剪贴板复制/粘贴解析工具（基于 `wincalc_engine` [PasteValidator]，对标微软计算器 CopyPasteManager）
///
/// 负责：
/// - 复制时剥离分组分隔符（千分位逗号、进制分组空格与 BiDi 不可见字符）
/// - 粘贴前通过 `wincalc_engine 0.1.0` 的 [PasteValidator] 执行严格格式/字长校验并转换为命令序列
/// - 兼容标准模式小规模科学计数法（如 `1.5e-3` 展开为 `0.0015`，避免标准模式忽略 `CMD_EXP`）
/// - 支持标准/科学模式表达式粘贴（如 `(2+3)*4`、`12+30=`）及程序员模式前缀/后缀与字长溢出校验
class PasteParser {
  PasteParser._();

  static const int maxPasteLength = PasteValidator.maxPasteableLength;

  static final RegExp _bidiAndCurrencyRe = RegExp(
    r'[\u200E\u200F\u202A-\u202E$€£¥]',
  );

  static final RegExp _formattedNumberRe = RegExp(
    r'^[+-]?(?:\d[\d,\s\u00A0\u202F]*\.?\d*|\.\d+)(?:[eE][+-]?\d+)?$',
  );

  static final RegExp _formattedProgrammerRe = RegExp(
    r'^[+-]?[0-9A-Fa-f,\s\u00A0\u202F]+$',
  );

  static final RegExp _decimalOrSciRegex = RegExp(
    r'^([+-])?(\d+(?:\.\d*)?|\.\d+)(?:[eE]([+-])?(\d{1,4}))?$',
  );

  static final RegExp _binaryOperatorRe = RegExp(r'[+\-*/^%]');

  /// 清理待复制的显示文本：剥离千分位逗号、进制分组空格与 BiDi 控制符，保留错误提示等非数值原文。
  static String cleanForCopy(String raw, {bool isProgrammer = false}) {
    final withoutBidi = raw
        .replaceAll(RegExp(r'[\u200E\u200F\u202A-\u202E]'), '')
        .trim();
    if (withoutBidi.isEmpty) return withoutBidi;

    final matchesNumeric = isProgrammer
        ? _formattedProgrammerRe.hasMatch(withoutBidi)
        : _formattedNumberRe.hasMatch(withoutBidi);
    if (!matchesNumeric) return withoutBidi;

    return withoutBidi.replaceAll(RegExp(r'[,\s\u00A0\u202F]'), '');
  }

  /// 解析计算器粘贴文本为引擎命令序列；若文本不合法则返回 `null`。
  static List<int>? parseCalculatorText(
    String raw, {
    required CalculatorMode mode,
    RadixType radix = RadixType.dec,
    WordSize wordSize = WordSize.qword,
    String decimalSeparator = '.',
    String thousandSeparator = ',',
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.length > maxPasteLength) return null;

    // 剥离不可见 BiDi 字符与常见货币符号，再交给 wincalc_engine PasteValidator 校验
    final preprocessed = trimmed
        .replaceAll(_bidiAndCurrencyRe, '')
        .replaceAll('\u00A0', ' ')
        .replaceAll('\u202F', ' ')
        .trim();
    if (preprocessed.isEmpty) return null;

    final calcMode = switch (mode) {
      CalculatorMode.standard => CalcMode.CALC_MODE_STANDARD,
      CalculatorMode.scientific => CalcMode.CALC_MODE_SCIENTIFIC,
      CalculatorMode.programmer => CalcMode.CALC_MODE_PROGRAMMER,
    };
    final calcRadix = switch (radix) {
      RadixType.hex => CalcRadixType.CALC_RADIX_HEX,
      RadixType.dec => CalcRadixType.CALC_RADIX_DECIMAL,
      RadixType.oct => CalcRadixType.CALC_RADIX_OCTAL,
      RadixType.bin => CalcRadixType.CALC_RADIX_BINARY,
    };
    final calcWordWidth = switch (wordSize) {
      WordSize.qword => CalcWordType.CALC_WORD_QWORD,
      WordSize.dword => CalcWordType.CALC_WORD_DWORD,
      WordSize.word => CalcWordType.CALC_WORD_WORD,
      WordSize.byte => CalcWordType.CALC_WORD_BYTE,
    };

    // 程序员 HEX 模式下显式拒绝二进制字面量前缀（如 0b1010），避免被误判为十六进制 0B1010
    if (mode == CalculatorMode.programmer &&
        radix == RadixType.hex &&
        RegExp(r"^[+-]?0[bB][01_\s,'`]+$").hasMatch(preprocessed)) {
      return null;
    }

    final validated = PasteValidator.validate(
      preprocessed,
      mode: calcMode,
      radix: calcRadix,
      wordWidth: calcWordWidth,
      decimalSeparator: decimalSeparator,
      thousandSeparator: thousandSeparator,
    );
    if (validated == null) return null;

    // 标准模式 CEngine 会忽略 CMD_EXP：若为单个科学计数法数值则展开为普通小数，超范围则拒绝
    if (mode == CalculatorMode.standard) {
      final sciMatch = _decimalOrSciRegex.firstMatch(validated);
      if (sciMatch != null && sciMatch.group(4) != null) {
        final mantissaSign = sciMatch.group(1);
        final mantissa = sciMatch.group(2)!;
        final expSign = sciMatch.group(3);
        final expDigits = sciMatch.group(4)!;
        final expanded = _tryExpandScientificToPlainDecimal(
          mantissa: mantissa,
          mantissaNeg: mantissaSign == '-',
          expValue: (expSign == '-' ? -1 : 1) * int.parse(expDigits),
        );
        if (expanded == null) return null;
        return _commandsForPlainDecimal(expanded);
      }
    }

    final translated = PasteValidator.toCommands(validated, mode: calcMode);
    if (translated.isEmpty) return null;

    final commands = <int>[CMD_CENTR, ...translated];

    // 粘贴带末尾 '=' 的表达式（如 "12+30="）时自动求值
    if (mode != CalculatorMode.programmer &&
        preprocessed.endsWith('=') &&
        validated.length > 1 &&
        _binaryOperatorRe.hasMatch(validated.substring(1))) {
      commands.add(CMD_EQUALS);
    }

    return commands;
  }

  static List<int> _commandsForPlainDecimal(String plain) {
    final isNeg = plain.startsWith('-');
    final body = isNeg ? plain.substring(1) : plain;
    final commands = <int>[CMD_CENTR];
    for (int i = 0; i < body.length; i++) {
      final ch = body[i];
      if (ch == '.') {
        commands.add(CMD_DECIMAL);
      } else {
        commands.add(CMD_0 + (ch.codeUnitAt(0) - 48));
      }
    }
    if (isNeg) commands.add(CMD_NEGATE);
    return commands;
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
      result = result
          .replaceFirst(RegExp(r'0+$'), '')
          .replaceFirst(RegExp(r'\.$'), '');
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
