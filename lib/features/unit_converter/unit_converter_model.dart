import 'dart:ui';

import 'package:safe_change_notifier/safe_change_notifier.dart';

import '../../core/services/unit_converter_service.dart';

/// 单位换算状态模型
///
/// 封装 [UnitConverterService]，将所有 FFI 调用、本地化与双向切换状态机
/// 从 Widget.build 中解耦，并缓存显示值与换算建议列表。
class UnitConverterModel extends SafeChangeNotifier {
  UnitConverterModel({
    required int categoryId,
    required this.allowNegative,
    int? initialFromUnitId,
    int? initialToUnitId,
    void Function(int unit1Id, int unit2Id)? onUnitsPersisted,
    UnitConverterService? service,
  }) : _service = service ?? UnitConverterService(),
       _onUnitsPersisted = onUnitsPersisted {
    _service.initialize(
      categoryId: categoryId,
      initialFromUnitId: initialFromUnitId,
      initialToUnitId: initialToUnitId,
    );
    _refreshSnapshot();
  }

  final UnitConverterService _service;
  final bool allowNegative;
  final void Function(int unit1Id, int unit2Id)? _onUnitsPersisted;

  /// 当前选中的是第 1 行（true）还是第 2 行（false）
  bool _isRow1Selected = true;
  bool get isRow1Selected => _isRow1Selected;

  String _value1 = '0';
  String get value1 => _value1;

  String _value2 = '0';
  String get value2 => _value2;

  ConverterUnit? _unit1;
  ConverterUnit? get unit1 => _unit1;

  ConverterUnit? _unit2;
  ConverterUnit? get unit2 => _unit2;

  List<ConverterUnit> _units = const [];
  List<ConverterUnit> get units => _units;

  List<Map<String, dynamic>> _suggestions = const [];
  List<Map<String, dynamic>> get suggestions => _suggestions;

  String get activeValue => _isRow1Selected ? _value1 : _value2;

  Locale? _lastLocale;

  /// 当语言环境变更时更新单位和建议文本本地化（在 didChangeDependencies 中调用，而非 build）
  void updateLocale(Locale locale) {
    if (_lastLocale == locale) return;
    _lastLocale = locale;
    _service.setLocale(locale);
    _refreshSnapshot();
  }

  /// 切换当前激活行，并立即同步引擎方向
  void selectRow({required bool row1}) {
    if (_isRow1Selected == row1) return;
    _isRow1Selected = row1;
    // 立即交换引擎的 from/to 方向，使后续单位下拉变更、取反、退格均作用于新激活行
    _service.switchActive();
    _refreshSnapshot();
  }

  /// 修改第 1 行单位
  void setUnit1(ConverterUnit unit) {
    if (_unit1?.id == unit.id) return;
    if (_isRow1Selected) {
      _service.setUnits(
        fromUnitId: unit.id,
        toUnitId: _service.toUnit?.id ?? unit.id,
      );
    } else {
      _service.setUnits(
        fromUnitId: _service.fromUnit?.id ?? unit.id,
        toUnitId: unit.id,
      );
    }
    _refreshSnapshot();
    _persistUnits();
  }

  /// 修改第 2 行单位
  void setUnit2(ConverterUnit unit) {
    if (_unit2?.id == unit.id) return;
    if (_isRow1Selected) {
      _service.setUnits(
        fromUnitId: _service.fromUnit?.id ?? unit.id,
        toUnitId: unit.id,
      );
    } else {
      _service.setUnits(
        fromUnitId: unit.id,
        toUnitId: _service.toUnit?.id ?? unit.id,
      );
    }
    _refreshSnapshot();
    _persistUnits();
  }

  void inputDigit(int digit) {
    _service.sendDigit(digit);
    _refreshSnapshot();
  }

  void inputDecimal() {
    _service.sendDecimal();
    _refreshSnapshot();
  }

  void inputNegate() {
    if (!allowNegative) return;
    _service.sendNegate();
    _refreshSnapshot();
  }

  void clear() {
    _service.sendClear();
    _refreshSnapshot();
  }

  void backspace() {
    _service.sendBackspace();
    _refreshSnapshot();
  }

  bool pasteText(String raw) {
    final ok = _service.pasteText(raw, allowNegative: allowNegative);
    if (ok) {
      _refreshSnapshot();
    }
    return ok;
  }

  void _refreshSnapshot() {
    _units = List.unmodifiable(_service.currentCategory?.units ?? const []);
    if (_isRow1Selected) {
      _value1 = _service.getFromValue();
      _value2 = _service.getToValue();
      _unit1 = _service.fromUnit;
      _unit2 = _service.toUnit;
    } else {
      _value1 = _service.getToValue();
      _value2 = _service.getFromValue();
      _unit1 = _service.toUnit;
      _unit2 = _service.fromUnit;
    }
    _suggestions = List.unmodifiable(_service.getSuggestedValues());
    notifyListeners();
  }

  void _persistUnits() {
    final u1 = _unit1?.id;
    final u2 = _unit2?.id;
    if (u1 != null && u2 != null) {
      _onUnitsPersisted?.call(u1, u2);
    }
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}

/// 会话级单位换算模型缓存
///
/// 按换算类别 key 保留当前数值与激活行，使切换导航模式后再返回时无需重新输入。
class UnitConverterSessionStore {
  UnitConverterSessionStore._();

  static final Map<String, UnitConverterModel> _cache = {};

  static UnitConverterModel obtain({
    required String key,
    required UnitConverterModel Function() create,
  }) {
    return _cache.putIfAbsent(key, create);
  }

  static void clear() {
    for (final model in _cache.values) {
      model.dispose();
    }
    _cache.clear();
  }
}
