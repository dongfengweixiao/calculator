import 'package:material_ui/material_ui.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';

import '../word_size_types.dart';
import 'shared_buttons.dart';

/// 位翻转面板
///
/// 使用 flutter_layout_grid 实现 8行×19列:
/// 第1/3/5/7行（0-indexed 0/2/4/6）为 BitFlipButton，其余为间距行。
///
/// ```
///   [63][62][61][60]   [59][58][57][56]   [55][54][53][52]   [51][50][49][48]  R0
///   [47][46][45][44]   [43][42][41][40]   [39][38][37][36]   [35][34][33][32]  R2
///   [31][30][29][28]   [27][26][25][24]   [23][22][21][20]   [19][18][17][16]  R4
///   [15][14][13][12]   [11][10][ 9][ 8]   [ 7][ 6][ 5][ 4]   [ 3][ 2][ 1][ 0]  R6
/// ```
class CalculatorProgrammerBitFlipPanel extends StatelessWidget {
  final WordSize wordSize;
  final String binValue;
  final String? rawBinary64;
  final bool hasError;
  final ValueChanged<int>? onBitToggled;

  const CalculatorProgrammerBitFlipPanel({
    super.key,
    this.wordSize = WordSize.qword,
    this.binValue = '0',
    this.rawBinary64,
    this.hasError = false,
    this.onBitToggled,
  });

  static int _enabledBitCount(WordSize size) => switch (size) {
    WordSize.qword => 64,
    WordSize.dword => 32,
    WordSize.word => 16,
    WordSize.byte => 8,
  };

  static const _separatorCols = {4, 9, 14};

  int _positionInRow(int col) {
    var pos = col;
    switch (col) {
      case > 14:
        pos -= 3;
      case > 9:
        pos -= 2;
      case > 4:
        pos -= 1;
    }
    return pos;
  }

  @override
  Widget build(BuildContext context) {
    final enabledBits = _enabledBitCount(wordSize);
    final compactBits = (rawBinary64 != null && rawBinary64!.length >= 64)
        ? rawBinary64!.replaceAll(' ', '')
        : binValue.replaceAll(' ', '');

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Divider(height: 1),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: LayoutGrid(
              columnSizes: [
                1.fr,
                1.fr,
                1.fr,
                1.fr,
                0.8.fr,
                1.fr,
                1.fr,
                1.fr,
                1.fr,
                0.8.fr,
                1.fr,
                1.fr,
                1.fr,
                1.fr,
                0.8.fr,
                1.fr,
                1.fr,
                1.fr,
                1.fr,
              ],
              rowSizes: [1.fr, 1.fr, 1.fr, 1.fr, 1.fr, 1.fr, 1.fr, 1.fr],
              columnGap: 1,
              rowGap: 1,
              children: [
                // 第1行：BitFlipButton (63..48)
                for (int col = 0; col < 19; col++)
                  if (!_separatorCols.contains(col))
                    _buildBitButton(
                      0,
                      col,
                      enabledBits,
                      compactBits,
                    ).withGridPlacement(columnStart: col, rowStart: 0),
                // 第2行：文本标签
                _buildTextLabel(
                  context,
                  '60',
                  60 < enabledBits,
                ).withGridPlacement(columnStart: 3, rowStart: 1),
                _buildTextLabel(
                  context,
                  '56',
                  56 < enabledBits,
                ).withGridPlacement(columnStart: 8, rowStart: 1),
                _buildTextLabel(
                  context,
                  '52',
                  52 < enabledBits,
                ).withGridPlacement(columnStart: 13, rowStart: 1),
                _buildTextLabel(
                  context,
                  '48',
                  48 < enabledBits,
                ).withGridPlacement(columnStart: 18, rowStart: 1),
                // 第3行：BitFlipButton (47..32)
                for (int col = 0; col < 19; col++)
                  if (!_separatorCols.contains(col))
                    _buildBitButton(
                      1,
                      col,
                      enabledBits,
                      compactBits,
                    ).withGridPlacement(columnStart: col, rowStart: 2),
                // 第4行：文本标签
                _buildTextLabel(
                  context,
                  '44',
                  44 < enabledBits,
                ).withGridPlacement(columnStart: 3, rowStart: 3),
                _buildTextLabel(
                  context,
                  '40',
                  40 < enabledBits,
                ).withGridPlacement(columnStart: 8, rowStart: 3),
                _buildTextLabel(
                  context,
                  '36',
                  36 < enabledBits,
                ).withGridPlacement(columnStart: 13, rowStart: 3),
                _buildTextLabel(
                  context,
                  '32',
                  32 < enabledBits,
                ).withGridPlacement(columnStart: 18, rowStart: 3),
                // 第5行：BitFlipButton (31..16)
                for (int col = 0; col < 19; col++)
                  if (!_separatorCols.contains(col))
                    _buildBitButton(
                      2,
                      col,
                      enabledBits,
                      compactBits,
                    ).withGridPlacement(columnStart: col, rowStart: 4),
                // 第6行：文本标签
                _buildTextLabel(
                  context,
                  '28',
                  28 < enabledBits,
                ).withGridPlacement(columnStart: 3, rowStart: 5),
                _buildTextLabel(
                  context,
                  '24',
                  24 < enabledBits,
                ).withGridPlacement(columnStart: 8, rowStart: 5),
                _buildTextLabel(
                  context,
                  '20',
                  20 < enabledBits,
                ).withGridPlacement(columnStart: 13, rowStart: 5),
                _buildTextLabel(
                  context,
                  '16',
                  16 < enabledBits,
                ).withGridPlacement(columnStart: 18, rowStart: 5),
                // 第7行：BitFlipButton (15..0)
                for (int col = 0; col < 19; col++)
                  if (!_separatorCols.contains(col))
                    _buildBitButton(
                      3,
                      col,
                      enabledBits,
                      compactBits,
                    ).withGridPlacement(columnStart: col, rowStart: 6),
                // 第8行：文本标签
                _buildTextLabel(
                  context,
                  '12',
                  12 < enabledBits,
                ).withGridPlacement(columnStart: 3, rowStart: 7),
                _buildTextLabel(
                  context,
                  '8',
                  8 < enabledBits,
                ).withGridPlacement(columnStart: 8, rowStart: 7),
                _buildTextLabel(
                  context,
                  '4',
                  4 < enabledBits,
                ).withGridPlacement(columnStart: 13, rowStart: 7),
                _buildTextLabel(
                  context,
                  '0',
                  0 < enabledBits,
                ).withGridPlacement(columnStart: 18, rowStart: 7),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextLabel(BuildContext context, String text, bool enabled) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return SizedBox.expand(
      child: Align(
        alignment: Alignment.topCenter,
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11,
            color: enabled ? color : color.withValues(alpha: 0.35),
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildBitButton(
    int bitRow,
    int col,
    int enabledBits,
    String compactBits,
  ) {
    final pos = _positionInRow(col);
    final bitNum = 63 - bitRow * 16 - pos;
    final idxFromLeft = compactBits.length - 1 - bitNum;
    final isChecked =
        idxFromLeft >= 0 &&
        idxFromLeft < compactBits.length &&
        compactBits.codeUnitAt(idxFromLeft) == 49; // '1'
    final isEnabled = !hasError && bitNum < enabledBits;

    return BitFlipButton(
      bitNumber: bitNum,
      isChecked: isChecked,
      isEnabled: isEnabled,
      onPressed: () => onBitToggled?.call(bitNum),
    );
  }
}

// BitFlipButton is now imported from shared_buttons.dart
