import 'package:wincalc_engine/wincalc_engine.dart';

/// 日期差值结果（年、月、周、天及总天数）
class DateDiffResult {
  final int years;
  final int months;
  final int weeks;
  final int days;
  final int totalDays;

  const DateDiffResult({
    required this.years,
    required this.months,
    required this.weeks,
    required this.days,
    required this.totalDays,
  });

  bool get isSameDate => totalDays == 0;
  bool get hasLargerUnits => years > 0 || months > 0 || weeks > 0;
}

/// 基于 `wincalc_engine 0.1.0` [DateCalculator] 的日期计算引擎封装
///
/// 与微软计算器 `DateCalculationEngine` 严格对齐：
/// - 加法按「年 → 月 → 日」分步钳制月末
/// - 减法按「日 → 月 → 年」分步钳制月末
/// - 差值计算采用原版逐级锚点算法并校验 `1601–9999` 合法年份范围
class DateCalculationEngine {
  DateCalculationEngine._();

  static const int minYear = 1601;
  static const int maxYear = 9999;

  /// 计算指定年月的天数
  static int daysInMonth(int year, int month) {
    return DateTime.utc(year, month + 1, 0).day;
  }

  /// 计算两个日期之间的相隔时间（忽略先后顺序，与微软计算器一致）
  static DateDiffResult calculateDifference(DateTime from, DateTime to) {
    final totalDays = DateCalculator.differenceInDays(from, to);
    if (totalDays == 0) {
      return const DateDiffResult(
        years: 0,
        months: 0,
        weeks: 0,
        days: 0,
        totalDays: 0,
      );
    }

    final diff = DateCalculator.calculateDifference(from, to);
    return DateDiffResult(
      years: diff.years,
      months: diff.months,
      weeks: diff.weeks,
      days: diff.days,
      totalDays: totalDays,
    );
  }

  /// 在指定日期上添加或减去年、月、日；超出合法范围返回 null
  static DateTime? addOrSubtract({
    required DateTime from,
    required bool isAdd,
    int years = 0,
    int months = 0,
    int days = 0,
  }) {
    final duration = DateDifference(years: years, months: months, days: days);
    final shifted = isAdd
        ? DateCalculator.addDuration(from, duration)
        : DateCalculator.subtractDuration(from, duration);

    if (shifted.year < minYear || shifted.year > maxYear) {
      return null;
    }
    return DateTime(shifted.year, shifted.month, shifted.day);
  }
}
