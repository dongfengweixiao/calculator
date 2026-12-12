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

/// 模仿微软计算器 DateCalculatorEngine 的纯 Dart 日期计算核心
class DateCalculationEngine {
  DateCalculationEngine._();

  static const int minYear = 1601;
  static const int maxYear = 9999;

  /// 计算指定年月的天数
  static int daysInMonth(int year, int month) {
    // DateTime.utc(year, month + 1, 0) 返回当月最后一天
    return DateTime.utc(year, month + 1, 0).day;
  }

  /// 向日期增加指定年/月（按日历规则将超出目标月天数的日钳制到月末）
  static DateTime _addYearsMonthsClamped(
    DateTime base,
    int addYears,
    int addMonths,
  ) {
    final totalMonths = (base.year * 12 + (base.month - 1)) +
        addYears * 12 +
        addMonths;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final clampedDay = base.day.clamp(1, daysInMonth(targetYear, targetMonth));
    return DateTime.utc(targetYear, targetMonth, clampedDay);
  }

  /// 计算两个日期之间的相隔时间（忽略先后顺序，与微软计算器一致）
  static DateDiffResult calculateDifference(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);

    if (a == b) {
      return const DateDiffResult(
        years: 0,
        months: 0,
        weeks: 0,
        days: 0,
        totalDays: 0,
      );
    }

    final start = a.isBefore(b) ? a : b;
    final end = a.isBefore(b) ? b : a;
    final totalDays = end.difference(start).inDays;

    // 计算完整年数
    int years = end.year - start.year;
    if (years > 0 && _addYearsMonthsClamped(start, years, 0).isAfter(end)) {
      years--;
    }

    // 计算完整月数
    int months = 0;
    while (months < 11) {
      final candidate = _addYearsMonthsClamped(start, years, months + 1);
      if (!candidate.isAfter(end)) {
        months++;
      } else {
        break;
      }
    }

    final afterYearsMonths = _addYearsMonthsClamped(start, years, months);
    final remainingDays = end.difference(afterYearsMonths).inDays;
    final weeks = remainingDays ~/ 7;
    final days = remainingDays % 7;

    return DateDiffResult(
      years: years,
      months: months,
      weeks: weeks,
      days: days,
      totalDays: totalDays,
    );
  }

  /// 在指定日期上添加或减去年、月、日；超出合法范围返回 null
  ///
  /// 对标微软计算器 DateCalculator.cs：
  /// - 加法顺序：年 → 月 → 日
  /// - 减法顺序：日 → 月 → 年（小单位优先）
  static DateTime? addOrSubtract({
    required DateTime from,
    required bool isAdd,
    int years = 0,
    int months = 0,
    int days = 0,
  }) {
    var current = DateTime.utc(from.year, from.month, from.day);

    if (isAdd) {
      final afterYm = _shiftYearsMonthsChecked(current, years, months);
      if (afterYm == null) return null;
      current = afterYm.add(Duration(days: days));
    } else {
      current = current.subtract(Duration(days: days));
      if (current.year < minYear || current.year > maxYear) return null;

      final afterMonths = _shiftYearsMonthsChecked(current, 0, -months);
      if (afterMonths == null) return null;

      final afterYears = _shiftYearsMonthsChecked(afterMonths, -years, 0);
      if (afterYears == null) return null;
      current = afterYears;
    }

    if (current.year < minYear || current.year > maxYear) {
      return null;
    }
    return DateTime(current.year, current.month, current.day);
  }

  static DateTime? _shiftYearsMonthsChecked(
    DateTime base,
    int deltaYears,
    int deltaMonths,
  ) {
    final totalMonths =
        (base.year * 12 + (base.month - 1)) + deltaYears * 12 + deltaMonths;
    if (totalMonths < 0) return null;

    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    if (targetYear < minYear || targetYear > maxYear) return null;

    final clampedDay = base.day.clamp(1, daysInMonth(targetYear, targetMonth));
    return DateTime.utc(targetYear, targetMonth, clampedDay);
  }
}
