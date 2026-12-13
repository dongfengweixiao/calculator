import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/view/header_bar.dart';
import '../../core/theme/app_icons.dart';
import '../../l10n/l10n.dart';
import '../calculators/widgets/shared_buttons.dart';
import 'date_calculation_engine.dart';
import 'date_calculation_model.dart';

/// 日期计算页面（模仿微软计算器 DateCalculator.xaml）
///
/// 支持两种子模式：
/// 1. 日期之间的相隔时间（年/月/周/天 + 总天数）
/// 2. 添加或减去天数（添加/减去 年/月/日）
class DateCalculationPage extends StatefulWidget {
  const DateCalculationPage({super.key, this.model});

  final DateCalculationModel? model;

  /// 当前活跃日期计算页面的结果复制回调（供 Ctrl+C / Cmd+C 调用）
  static VoidCallback? activeCopyCallback;

  @override
  State<DateCalculationPage> createState() => _DateCalculationPageState();
}

class _DateCalculationPageState extends State<DateCalculationPage> {
  DateCalculationModel get _model =>
      widget.model ?? DateCalculationModel.session;

  String _currentPrimaryResult = '';

  @override
  void initState() {
    super.initState();
    DateCalculationPage.activeCopyCallback = _copyCurrentResult;
  }

  @override
  void dispose() {
    if (DateCalculationPage.activeCopyCallback == _copyCurrentResult) {
      DateCalculationPage.activeCopyCallback = null;
    }
    super.dispose();
  }

  Future<void> _copyCurrentResult() async {
    if (_currentPrimaryResult.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _currentPrimaryResult));
  }

  Future<void> _showResultCopyMenu(
    BuildContext context,
    Offset globalPos,
    String text,
  ) async {
    if (text.isEmpty) return;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(globalPos.dx, globalPos.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      items: [PopupMenuItem(value: 'copy', child: Text(context.l10n.copy))],
    );
    if (choice == 'copy') {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }

  Future<void> _pickDate({
    required DateTime initialDate,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(DateCalculationEngine.minYear, 1, 1),
      lastDate: DateTime(2550, 12, 31),
    );
    if (picked != null && mounted) {
      onSelected(picked);
    }
  }

  String _formatShortDate(BuildContext context, DateTime date) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMd(locale).format(date);
  }

  String _formatLongDate(BuildContext context, DateTime date) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMMEEEEd(locale).format(date);
  }

  String _formatDiffPrimary(BuildContext context, DateDiffResult diff) {
    final l10n = context.l10n;
    if (diff.isSameDate) return l10n.sameDates;

    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final parts = <String>[];

    String fmt(int value, String singular, String plural) {
      final unit = value == 1 ? singular : plural;
      return isZh ? '$value$unit' : '$value $unit';
    }

    if (diff.years > 0) {
      parts.add(fmt(diff.years, l10n.unitYearSingular, l10n.unitYearPlural));
    }
    if (diff.months > 0) {
      parts.add(
        fmt(diff.months, l10n.unitMonthSingular, l10n.unitMonthPlural),
      );
    }
    if (diff.weeks > 0) {
      parts.add(fmt(diff.weeks, l10n.unitWeekSingular, l10n.unitWeekPlural));
    }
    if (diff.days > 0) {
      parts.add(fmt(diff.days, l10n.unitDaySingular, l10n.unitDayPlural));
    }
    return parts.join(isZh ? '、' : ', ');
  }

  String _formatTotalDays(BuildContext context, int totalDays) {
    final l10n = context.l10n;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final unit = totalDays == 1 ? l10n.unitDaySingular : l10n.unitDayPlural;
    return isZh ? '$totalDays$unit' : '$totalDays $unit';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 480;
    final resultFontSize = isWide ? 22.0 : 18.0;

    return Scaffold(
      appBar: HeaderBar(adaptive: true, title: Text(l10n.dateCalculationMode)),
      body: ListenableBuilder(
        listenable: _model,
        builder: (context, _) => Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isWide ? 456 : double.infinity,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonHideUnderline(
                    child: DropdownButton<DateCalcMode>(
                      value: _model.mode,
                      isDense: true,
                      icon: const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Icon(CalculatorIcons.downArrow, size: 12),
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: DateCalcMode.difference,
                          child: Text(l10n.differenceBetweenDates),
                        ),
                        DropdownMenuItem(
                          value: DateCalcMode.addSubtract,
                          child: Text(l10n.addOrSubtractDays),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          _model.setMode(value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_model.mode == DateCalcMode.difference)
                    _buildDifferenceSection(context, resultFontSize)
                  else
                    _buildAddSubtractSection(context, resultFontSize),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDifferenceSection(BuildContext context, double resultFontSize) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final diff = DateCalculationEngine.calculateDifference(
      _model.diffFrom,
      _model.diffTo,
    );
    final primaryText = _formatDiffPrimary(context, diff);
    _currentPrimaryResult = primaryText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldCaption(l10n.fromDate),
        const SizedBox(height: 4),
        _DatePickerTrigger(
          label: _formatShortDate(context, _model.diffFrom),
          onPressed: () => _pickDate(
            initialDate: _model.diffFrom,
            onSelected: _model.setDiffFrom,
          ),
        ),
        const SizedBox(height: 20),
        _FieldCaption(l10n.toDate),
        const SizedBox(height: 4),
        _DatePickerTrigger(
          label: _formatShortDate(context, _model.diffTo),
          onPressed: () => _pickDate(
            initialDate: _model.diffTo,
            onSelected: _model.setDiffTo,
          ),
        ),
        const SizedBox(height: 24),
        _FieldCaption(l10n.difference),
        const SizedBox(height: 6),
        GestureDetector(
          onSecondaryTapDown: (d) =>
              _showResultCopyMenu(context, d.globalPosition, primaryText),
          onLongPressStart: (d) =>
              _showResultCopyMenu(context, d.globalPosition, primaryText),
          child: SelectableText(
            primaryText,
            style: TextStyle(
              fontSize: resultFontSize,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        if (diff.hasLargerUnits) ...[
          const SizedBox(height: 6),
          SelectableText(
            _formatTotalDays(context, diff.totalDays),
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAddSubtractSection(BuildContext context, double resultFontSize) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final resultDate = DateCalculationEngine.addOrSubtract(
      from: _model.offsetFrom,
      isAdd: _model.isAdd,
      years: _model.years,
      months: _model.months,
      days: _model.days,
    );
    final resultText = resultDate != null
        ? _formatLongDate(context, resultDate)
        : l10n.dateOutOfBounds;
    _currentPrimaryResult = resultDate != null ? resultText : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldCaption(l10n.fromDate),
        const SizedBox(height: 4),
        _DatePickerTrigger(
          label: _formatShortDate(context, _model.offsetFrom),
          onPressed: () => _pickDate(
            initialDate: _model.offsetFrom,
            onSelected: _model.setOffsetFrom,
          ),
        ),
        const SizedBox(height: 20),
        RadioGroup<bool>(
          groupValue: _model.isAdd,
          onChanged: (value) {
            if (value != null) _model.setIsAdd(value);
          },
          child: Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: () => _model.setIsAdd(true),
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, top: 4, bottom: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Radio<bool>(
                        value: true,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      const SizedBox(width: 4),
                      Text(l10n.add, style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: () => _model.setIsAdd(false),
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, top: 4, bottom: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Radio<bool>(
                        value: false,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      const SizedBox(width: 4),
                      Text(l10n.subtract, style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _NumberOffsetDropdown(
                label: l10n.years,
                value: _model.years,
                onChanged: _model.setYears,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _NumberOffsetDropdown(
                label: l10n.months,
                value: _model.months,
                onChanged: _model.setMonths,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _NumberOffsetDropdown(
                label: l10n.days,
                value: _model.days,
                onChanged: _model.setDays,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _FieldCaption(l10n.dateLabel),
        const SizedBox(height: 6),
        GestureDetector(
          onSecondaryTapDown: resultDate == null
              ? null
              : (d) =>
                    _showResultCopyMenu(context, d.globalPosition, resultText),
          onLongPressStart: resultDate == null
              ? null
              : (d) =>
                    _showResultCopyMenu(context, d.globalPosition, resultText),
          child: SelectableText(
            resultText,
            style: TextStyle(
              fontSize: resultFontSize,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _FieldCaption extends StatelessWidget {
  const _FieldCaption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _DatePickerTrigger extends StatelessWidget {
  const _DatePickerTrigger({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: CalcButtonStyles.subtle(context).copyWith(
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 10),
          const Icon(CalculatorIcons.dateCalculation, size: 15),
        ],
      ),
    );
  }
}

class _NumberOffsetDropdown extends StatelessWidget {
  const _NumberOffsetDropdown({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  static const int _maxValue = 999;
  static const double _itemHeight = 36.0;
  static const double _menuMaxHeight = 280.0;

  Future<void> _openPicker(BuildContext context) async {
    final renderBox = context.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (renderBox == null || overlay == null) return;

    final origin = renderBox.localToGlobal(Offset.zero, ancestor: overlay);
    final size = renderBox.size;
    final menuWidth = size.width.clamp(80.0, 160.0);
    final left = origin.dx.clamp(8.0, overlay.size.width - menuWidth - 8.0);
    final preferredTop = origin.dy + size.height + 4.0;
    final top = preferredTop + _menuMaxHeight <= overlay.size.height - 8.0
        ? preferredTop
        : (origin.dy - _menuMaxHeight - 4.0).clamp(
            8.0,
            (overlay.size.height - _menuMaxHeight - 8.0).clamp(
              8.0,
              double.infinity,
            ),
          );

    final selected = await showGeneralDialog<int>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 100),
      pageBuilder: (dialogContext, _, _) => _VirtualizedOffsetMenu(
        left: left,
        top: top,
        width: menuWidth,
        maxHeight: _menuMaxHeight,
        itemHeight: _itemHeight,
        maxValue: _maxValue,
        initialValue: value,
      ),
    );
    if (selected != null) {
      onChanged(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fillColor = isDark
        ? const Color(0xFF323232)
        : const Color(0xFFFFFFFF);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.12);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldCaption(label),
        const SizedBox(height: 6),
        Builder(
          builder: (anchorContext) => Material(
            color: fillColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: BorderSide(color: borderColor),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: () => _openPicker(anchorContext),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$value',
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Icon(
                      CalculatorIcons.downArrow,
                      size: 11,
                      color: theme.colorScheme.onSurface,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VirtualizedOffsetMenu extends StatefulWidget {
  const _VirtualizedOffsetMenu({
    required this.left,
    required this.top,
    required this.width,
    required this.maxHeight,
    required this.itemHeight,
    required this.maxValue,
    required this.initialValue,
  });

  final double left;
  final double top;
  final double width;
  final double maxHeight;
  final double itemHeight;
  final int maxValue;
  final int initialValue;

  @override
  State<_VirtualizedOffsetMenu> createState() => _VirtualizedOffsetMenuState();
}

class _VirtualizedOffsetMenuState extends State<_VirtualizedOffsetMenu> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    final initialOffset = (widget.initialValue * widget.itemHeight - 72.0)
        .clamp(0.0, widget.maxValue * widget.itemHeight);
    _scrollController = ScrollController(initialScrollOffset: initialOffset);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFFFFFFF);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.09);

    return Stack(
      children: [
        Positioned(
          left: widget.left,
          top: widget.top,
          width: widget.width,
          height: widget.maxHeight,
          child: Material(
            color: bgColor,
            elevation: 8,
            shadowColor: Colors.black.withValues(alpha: 0.28),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: widget.maxValue + 1,
                itemExtent: widget.itemHeight,
                itemBuilder: (context, index) {
                  final selected = index == widget.initialValue;
                  return InkWell(
                    onTap: () => Navigator.of(context).pop(index),
                    child: Container(
                      color: selected
                          ? theme.colorScheme.primary.withValues(alpha: 0.14)
                          : Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$index',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.normal,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
