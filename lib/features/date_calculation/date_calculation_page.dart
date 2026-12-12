import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/view/header_bar.dart';
import '../../core/theme/app_icons.dart';
import '../../l10n/l10n.dart';
import '../calculators/widgets/shared_buttons.dart';
import 'date_calculation_engine.dart';

enum _DateCalcMode { difference, addSubtract }

/// 日期计算页面（模仿微软计算器 DateCalculator.xaml）
///
/// 支持两种子模式：
/// 1. 日期之间的相隔时间（年/月/周/天 + 总天数）
/// 2. 添加或减去天数（添加/减去 年/月/日）
class DateCalculationPage extends StatefulWidget {
  const DateCalculationPage({super.key});

  @override
  State<DateCalculationPage> createState() => _DateCalculationPageState();
}

class _DateCalculationPageState extends State<DateCalculationPage> {
  _DateCalcMode _mode = _DateCalcMode.difference;

  // 日期差值模式状态
  late DateTime _diffFrom;
  late DateTime _diffTo;

  // 添加/减去天数模式状态
  late DateTime _offsetFrom;
  bool _isAdd = true;
  int _years = 0;
  int _months = 0;
  int _days = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _diffFrom = today;
    _diffTo = today;
    _offsetFrom = today;
  }

  Future<void> _pickDate({
    required DateTime initialDate,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900, 1, 1),
      lastDate: DateTime(2550, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() => onSelected(picked));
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
      return isZh ? '$value $unit' : '$value $unit';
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
    final unit = totalDays == 1 ? l10n.unitDaySingular : l10n.unitDayPlural;
    return '$totalDays $unit';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 480;
    final resultFontSize = isWide ? 22.0 : 18.0;

    return Scaffold(
      appBar: HeaderBar(adaptive: true, title: Text(l10n.dateCalculationMode)),
      body: Align(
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
                // 模式选择下拉框
                DropdownButtonHideUnderline(
                  child: DropdownButton<_DateCalcMode>(
                    value: _mode,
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
                        value: _DateCalcMode.difference,
                        child: Text(l10n.differenceBetweenDates),
                      ),
                      DropdownMenuItem(
                        value: _DateCalcMode.addSubtract,
                        child: Text(l10n.addOrSubtractDays),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _mode = value);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 24),
                if (_mode == _DateCalcMode.difference)
                  _buildDifferenceSection(context, resultFontSize)
                else
                  _buildAddSubtractSection(context, resultFontSize),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDifferenceSection(BuildContext context, double resultFontSize) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final diff = DateCalculationEngine.calculateDifference(_diffFrom, _diffTo);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldCaption(l10n.fromDate),
        const SizedBox(height: 4),
        _DatePickerTrigger(
          label: _formatShortDate(context, _diffFrom),
          onPressed: () => _pickDate(
            initialDate: _diffFrom,
            onSelected: (d) => _diffFrom = d,
          ),
        ),
        const SizedBox(height: 20),
        _FieldCaption(l10n.toDate),
        const SizedBox(height: 4),
        _DatePickerTrigger(
          label: _formatShortDate(context, _diffTo),
          onPressed: () => _pickDate(
            initialDate: _diffTo,
            onSelected: (d) => _diffTo = d,
          ),
        ),
        const SizedBox(height: 24),
        _FieldCaption(l10n.difference),
        const SizedBox(height: 6),
        SelectableText(
          _formatDiffPrimary(context, diff),
          style: TextStyle(
            fontSize: resultFontSize,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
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
      from: _offsetFrom,
      isAdd: _isAdd,
      years: _years,
      months: _months,
      days: _days,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldCaption(l10n.fromDate),
        const SizedBox(height: 4),
        _DatePickerTrigger(
          label: _formatShortDate(context, _offsetFrom),
          onPressed: () => _pickDate(
            initialDate: _offsetFrom,
            onSelected: (d) => _offsetFrom = d,
          ),
        ),
        const SizedBox(height: 20),
        RadioGroup<bool>(
          groupValue: _isAdd,
          onChanged: (value) {
            if (value != null) setState(() => _isAdd = value);
          },
          child: Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: () => setState(() => _isAdd = true),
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
                onTap: () => setState(() => _isAdd = false),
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
                value: _years,
                onChanged: (v) => setState(() => _years = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _NumberOffsetDropdown(
                label: l10n.months,
                value: _months,
                onChanged: (v) => setState(() => _months = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _NumberOffsetDropdown(
                label: l10n.days,
                value: _days,
                onChanged: (v) => setState(() => _days = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _FieldCaption(l10n.dateLabel),
        const SizedBox(height: 6),
        SelectableText(
          resultDate != null
              ? _formatLongDate(context, resultDate)
              : l10n.dateOutOfBounds,
          style: TextStyle(
            fontSize: resultFontSize,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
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

  static final List<int> _values = List.generate(1000, (i) => i);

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
        Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value,
              isExpanded: true,
              menuMaxHeight: 280,
              icon: const Icon(CalculatorIcons.downArrow, size: 11),
              style: TextStyle(
                fontSize: 14,
                color: theme.colorScheme.onSurface,
              ),
              items: _values
                  .map(
                    (n) => DropdownMenuItem<int>(value: n, child: Text('$n')),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ),
      ],
    );
  }
}
