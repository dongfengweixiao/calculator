import 'package:material_ui/material_ui.dart';

import '../radix_types.dart';
import 'radix_button.dart';

/// 程序员计算器进制选择面板
///
/// 4行×1列布局（HEX / DEC / OCT / BIN），BIN 行随 64 位二进制长度自动换行展开。
class CalculatorProgrammerOperators extends StatelessWidget {
  final RadixType selectedRadix;
  final String hexValue;
  final String decValue;
  final String octValue;
  final String binValue;
  final ValueChanged<RadixType>? onRadixChanged;

  const CalculatorProgrammerOperators({
    super.key,
    this.selectedRadix = RadixType.dec,
    this.hexValue = '0',
    this.decValue = '0',
    this.octValue = '0',
    this.binValue = '0',
    this.onRadixChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RadixButton(
          radix: RadixType.hex,
          isSelected: selectedRadix == RadixType.hex,
          value: hexValue,
          onPressed: () => onRadixChanged?.call(RadixType.hex),
        ),
        RadixButton(
          radix: RadixType.dec,
          isSelected: selectedRadix == RadixType.dec,
          value: decValue,
          onPressed: () => onRadixChanged?.call(RadixType.dec),
        ),
        RadixButton(
          radix: RadixType.oct,
          isSelected: selectedRadix == RadixType.oct,
          value: octValue,
          onPressed: () => onRadixChanged?.call(RadixType.oct),
        ),
        RadixButton(
          radix: RadixType.bin,
          isSelected: selectedRadix == RadixType.bin,
          value: binValue,
          onPressed: () => onRadixChanged?.call(RadixType.bin),
        ),
      ],
    );
  }
}
