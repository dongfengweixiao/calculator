import 'package:safe_change_notifier/safe_change_notifier.dart';

/// 日期计算子模式
enum DateCalcMode { difference, addSubtract }

/// 会话级日期计算状态模型（对标微软计算器 `DateCalculatorViewModel`）
///
/// 切离日期计算页面后再返回时保留当前选择的子模式、起止日期及偏移值；
/// 切换「日期差值」与「添加/减去天数」子模式时同步起始日期。
class DateCalculationModel extends SafeChangeNotifier {
  DateCalculationModel({DateTime? initialDate}) {
    final now = initialDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _diffFrom = today;
    _diffTo = today;
    _offsetFrom = today;
  }

  /// 应用会话期间共享实例（避免路由替换后丢失用户已选日期）
  static final DateCalculationModel session = DateCalculationModel();

  DateCalcMode _mode = DateCalcMode.difference;
  DateCalcMode get mode => _mode;

  late DateTime _diffFrom;
  DateTime get diffFrom => _diffFrom;

  late DateTime _diffTo;
  DateTime get diffTo => _diffTo;

  late DateTime _offsetFrom;
  DateTime get offsetFrom => _offsetFrom;

  bool _isAdd = true;
  bool get isAdd => _isAdd;

  int _years = 0;
  int get years => _years;

  int _months = 0;
  int get months => _months;

  int _days = 0;
  int get days => _days;

  /// 切换子模式时同步起始日期（对标微软计算器 `DateCalculator.xaml.cs`）
  void setMode(DateCalcMode mode) {
    if (_mode == mode) return;
    if (mode == DateCalcMode.addSubtract) {
      _offsetFrom = _diffFrom;
    } else {
      _diffFrom = _offsetFrom;
    }
    _mode = mode;
    notifyListeners();
  }

  void setDiffFrom(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (_diffFrom == normalized) return;
    _diffFrom = normalized;
    notifyListeners();
  }

  void setDiffTo(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (_diffTo == normalized) return;
    _diffTo = normalized;
    notifyListeners();
  }

  void setOffsetFrom(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (_offsetFrom == normalized) return;
    _offsetFrom = normalized;
    notifyListeners();
  }

  void setIsAdd(bool isAdd) {
    if (_isAdd == isAdd) return;
    _isAdd = isAdd;
    notifyListeners();
  }

  void setYears(int value) {
    if (_years == value) return;
    _years = value;
    notifyListeners();
  }

  void setMonths(int value) {
    if (_months == value) return;
    _months = value;
    notifyListeners();
  }

  void setDays(int value) {
    if (_days == value) return;
    _days = value;
    notifyListeners();
  }
}
