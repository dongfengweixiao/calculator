import 'dart:ffi';
import 'package:ffi/ffi.dart';
import 'package:logging/logging.dart';
import 'package:wincalc_engine/wincalc_engine.dart';
// ignore: implementation_imports
import 'package:wincalc_engine/src/l10n_switch.dart';

import '../utils/unit_icons.dart';

/// Unit data model from the native converter
class ConverterUnit {
  final int id;
  final String name;
  final String abbreviation;
  final bool isWhimsical;

  /// 本地化后的单位名称，由 [UnitConverterService.setLocale] 填充
  String localizedName;

  /// 本地化后的单位缩写，由 [UnitConverterService.setLocale] 填充
  String localizedAbbreviation;

  ConverterUnit({
    required this.id,
    required this.name,
    required this.abbreviation,
    this.isWhimsical = false,
  }) : localizedName = name,
       localizedAbbreviation = abbreviation;

  @override
  String toString() => '$name ($abbreviation)';
}

/// Category data model from the native converter
class ConverterCategory {
  final int id;
  final String name;
  final List<ConverterUnit> units;

  const ConverterCategory({
    required this.id,
    required this.name,
    required this.units,
  });
}

/// Simple unit converter service - follows Microsoft Calculator architecture
class UnitConverterService {
  static final log = Logger('UnitConverterService');

  Pointer<UnitConverterInstance>? _converter;
  bool _isInitialized = false;

  /// Current category
  ConverterCategory? _currentCategory;

  /// Whimsical unit IDs reported dynamically by the native engine for current category
  final Set<int> _whimsicalUnitIds = {};

  bool _switchedActive = false;

  ConverterUnit? _fromType;
  ConverterUnit? _toType;

  /// Display values
  String _currentDisplay = '0';
  String _returnDisplay = '0';

  /// 当前本地化实例
  WincalcLocalizations? _l10n;

  /// 设置本地化实例，并刷新当前类别的单位本地化名称
  void setLocale(WincalcLocalizations l10n) {
    if (_l10n?.localeName == l10n.localeName) return;
    _l10n = l10n;
    _localizeUnits();
  }

  /// Whether the converter is initialized
  bool get isInitialized => _isInitialized;

  /// Current category
  ConverterCategory? get currentCategory => _currentCategory;

  /// Current from unit
  ConverterUnit? get fromUnit => _fromType;

  /// Current to unit
  ConverterUnit? get toUnit => _toType;

  /// Initialize the converter with a specific category and optional saved unit IDs
  void initialize({
    int categoryId = 11,
    int? initialFromUnitId,
    int? initialToUnitId,
  }) {
    if (_isInitialized) {
      dispose();
    }
    _converter = unit_converter_create();
    _isInitialized = true;
    _switchedActive = false;
    _setCategory(
      categoryId,
      initialFromUnitId: initialFromUnitId,
      initialToUnitId: initialToUnitId,
    );
  }

  /// Dispose the converter
  void dispose() {
    if (_isInitialized && _converter != null) {
      unit_converter_destroy(_converter!);
      _converter = null;
      _isInitialized = false;
      _currentCategory = null;
      _whimsicalUnitIds.clear();
      _fromType = null;
      _toType = null;
      _switchedActive = false;
    }
  }

  /// Get all available categories
  List<ConverterCategory> getAllCategories() {
    if (!_isInitialized) {
      throw StateError('UnitConverterService not initialized');
    }

    final categories = <ConverterCategory>[];
    final categoryCount = unit_converter_get_category_count(_converter!);

    for (int i = 0; i < categoryCount; i++) {
      final nameBuffer = calloc<Char>(256);
      try {
        final length = unit_converter_get_category_name(
          _converter!,
          i,
          nameBuffer,
          256,
        );
        final name = nameBuffer.cast<Utf8>().toDartString(length: length);
        final id = unit_converter_get_category_id(_converter!, i);

        // Temporarily set category to get units
        final currentCat = unit_converter_get_current_category(_converter!);
        unit_converter_set_category(_converter!, id);

        // Get units for this category
        final units = _getUnitsForCategory();

        // Restore previous category
        if (currentCat >= 0) {
          unit_converter_set_category(_converter!, currentCat);
        }

        categories.add(ConverterCategory(id: id, name: name, units: units));
      } finally {
        calloc.free(nameBuffer);
      }
    }

    return categories;
  }

  /// Set the current category, honoring native engine defaults unless saved IDs are provided
  void _setCategory(
    int categoryId, {
    int? initialFromUnitId,
    int? initialToUnitId,
  }) {
    if (!_isInitialized) {
      throw StateError('UnitConverterService not initialized');
    }

    unit_converter_set_category(_converter!, categoryId);
    final units = _getUnitsForCategory();
    _currentCategory = ConverterCategory(
      id: categoryId,
      name: _getCategoryName(categoryId),
      units: units,
    );

    if (units.isNotEmpty) {
      final engineFromId = unit_converter_get_from_unit(_converter!);
      final engineToId = unit_converter_get_to_unit(_converter!);

      ConverterUnit? findById(int? id) {
        if (id == null) return null;
        for (final u in units) {
          if (u.id == id) return u;
        }
        return null;
      }

      final chosenFrom =
          findById(initialFromUnitId) ??
          findById(engineFromId) ??
          units[0];
      final chosenTo =
          findById(initialToUnitId) ??
          findById(engineToId) ??
          (units.length > 1 ? units[1] : units[0]);

      _fromType = chosenFrom;
      _toType = chosenTo;

      if (chosenFrom.id != engineFromId) {
        unit_converter_set_from_unit(_converter!, chosenFrom.id);
      }
      if (chosenTo.id != engineToId) {
        unit_converter_set_to_unit(_converter!, chosenTo.id);
      }

      _localizeUnits();
      _readCurrentValues();
    }
  }

  /// Get category name by ID
  String _getCategoryName(int categoryId) {
    final nameBuffer = calloc<Char>(256);
    try {
      final categoryCount = unit_converter_get_category_count(_converter!);
      for (int i = 0; i < categoryCount; i++) {
        if (unit_converter_get_category_id(_converter!, i) == categoryId) {
          final length = unit_converter_get_category_name(
            _converter!,
            i,
            nameBuffer,
            256,
          );
          return nameBuffer.cast<Utf8>().toDartString(length: length);
        }
      }
      return 'Unknown';
    } finally {
      calloc.free(nameBuffer);
    }
  }

  /// Get all units for the current category (excluding whimsical units from dropdowns)
  List<ConverterUnit> _getUnitsForCategory() {
    final units = <ConverterUnit>[];
    _whimsicalUnitIds.clear();
    final unitCount = unit_converter_get_unit_count(_converter!);

    final categoryId = unit_converter_get_current_category(_converter!);
    log.fine('=== Units in Category $categoryId ===');

    for (int i = 0; i < unitCount; i++) {
      final nameBuffer = calloc<Char>(256);
      final abbrBuffer = calloc<Char>(64);

      try {
        final nameLength = unit_converter_get_unit_name(
          _converter!,
          i,
          nameBuffer,
          256,
        );
        final abbrLength = unit_converter_get_unit_abbreviation(
          _converter!,
          i,
          abbrBuffer,
          64,
        );
        final id = unit_converter_get_unit_id(_converter!, i);
        final isWhimsical = unit_converter_is_unit_whimsical(_converter!, i) != 0;

        final name = nameBuffer.cast<Utf8>().toDartString(length: nameLength);
        final abbr = abbrBuffer.cast<Utf8>().toDartString(length: abbrLength);

        log.fine(
          '  Unit ID: $id, Name: "$name", Abbr: "$abbr", IsWhimsical: $isWhimsical',
        );

        if (isWhimsical) {
          _whimsicalUnitIds.add(id);
          continue;
        }

        units.add(
          ConverterUnit(
            id: id,
            name: name,
            abbreviation: abbr,
            isWhimsical: false,
          ),
        );
      } finally {
        calloc.free(nameBuffer);
        calloc.free(abbrBuffer);
      }
    }

    log.fine('=====================================\n');
    return units;
  }

  /// Re-hydrate engine active input buffer from [_currentDisplay] when needed after swap
  void _syncEngineInputIfSwitched({required bool allowNegative}) {
    if (!_switchedActive) return;
    _replayValueToEngine(_currentDisplay, allowNegative: allowNegative);
  }

  /// Feed a validated numeric string into the engine's current active buffer
  void _replayValueToEngine(String display, {required bool allowNegative}) {
    final cleaned = display.replaceAll(',', '').replaceAll(' ', '').trim();
    unit_converter_send_command(_converter!, UNIT_CMD_CLEAR);
    if (cleaned.isEmpty || cleaned == '0') return;

    final isNegative = cleaned.startsWith('-');
    final start = (isNegative || cleaned.startsWith('+')) ? 1 : 0;

    // 科学计数法等非纯小数字符串不逐字符回放（避免破坏指数），保持清零由新输入覆盖
    var fedAny = false;
    var seenDecimal = false;
    for (int i = start; i < cleaned.length; i++) {
      final ch = cleaned[i];
      final code = ch.codeUnitAt(0);
      if (code >= 48 && code <= 57) {
        unit_converter_send_command(_converter!, code - 48);
        fedAny = true;
      } else if (ch == '.' && !seenDecimal) {
        seenDecimal = true;
        unit_converter_send_command(_converter!, UNIT_CMD_DECIMAL);
        fedAny = true;
      } else {
        // 包含科学计数法 e/E 等字符，回退清零
        unit_converter_send_command(_converter!, UNIT_CMD_CLEAR);
        return;
      }
    }
    if (fedAny && isNegative && allowNegative) {
      unit_converter_send_command(_converter!, UNIT_CMD_NEGATE);
    }
  }

  /// Set the current unit selections
  void setUnits({required int fromUnitId, required int toUnitId}) {
    if (!_isInitialized) return;

    final category = _currentCategory;
    if (category == null) return;

    final wasSwitched = _switchedActive;
    if (wasSwitched) {
      // 交换后引擎内部 m_currentDisplay 可能为空，先将当前激活值回填再重新换算
      _syncEngineInputIfSwitched(allowNegative: true);
    }

    _fromType = category.units.firstWhere((u) => u.id == fromUnitId);
    _toType = category.units.firstWhere((u) => u.id == toUnitId);

    unit_converter_set_from_unit(_converter!, fromUnitId);
    unit_converter_set_to_unit(_converter!, toUnitId);

    _readCurrentValues();
    // 对标微软计算器：切换单位后下次数字输入重新开始
    _switchedActive = true;
  }

  /// Switch active field (when user clicks the other input)
  void switchActive([String? newValue]) {
    if (!_isInitialized) return;

    unit_converter_swap_units(_converter!);

    final tempUnit = _fromType;
    _fromType = _toType;
    _toType = tempUnit;

    // 同步交换显示值：原目标值成为新的当前激活值，原源值成为目标值
    final previousFrom = _currentDisplay;
    _currentDisplay = newValue ?? _returnDisplay;
    _returnDisplay = previousFrom;

    _switchedActive = true;
  }

  /// Send a digit command to the converter
  void sendDigit(int digit) {
    if (!_isInitialized) return;

    if (digit >= 0 && digit <= 9) {
      if (_switchedActive) {
        _switchedActive = false;
        unit_converter_send_command(_converter!, UNIT_CMD_CLEAR);
      }

      unit_converter_send_command(_converter!, digit);
      _readCurrentValues();
    }
  }

  /// Send a decimal point command
  void sendDecimal() {
    if (!_isInitialized) return;

    if (_switchedActive) {
      _switchedActive = false;
      unit_converter_send_command(_converter!, UNIT_CMD_CLEAR);
    }

    unit_converter_send_command(_converter!, UNIT_CMD_DECIMAL);
    _readCurrentValues();
  }

  /// Send a negate command (对标微软计算器：切换焦点后按 ± 直接对当前值取反，不清零)
  void sendNegate() {
    if (!_isInitialized) return;

    if (_switchedActive) {
      _syncEngineInputIfSwitched(allowNegative: true);
      _switchedActive = false;
    }

    unit_converter_send_command(_converter!, UNIT_CMD_NEGATE);
    _readCurrentValues();
  }

  /// Send a backspace command (对标微软计算器：刚切换焦点后按退格先清空为 0)
  void sendBackspace() {
    if (!_isInitialized) return;

    if (_switchedActive) {
      _switchedActive = false;
      unit_converter_send_command(_converter!, UNIT_CMD_CLEAR);
      _readCurrentValues();
      return;
    }

    unit_converter_send_command(_converter!, UNIT_CMD_BACKSPACE);
    _readCurrentValues();
  }

  /// Validate and parse numeric text suitable for the unit converter.
  /// Returns cleaned digits/decimal (with optional leading '-') or null if invalid.
  static String? sanitizePasteText(String text, {bool allowNegative = false}) {
    final cleaned = text.replaceAll(',', '').replaceAll(' ', '').trim();
    if (cleaned.isEmpty) return null;

    var start = 0;
    var isNegative = false;
    if (cleaned.startsWith('-')) {
      if (!allowNegative) return null;
      isNegative = true;
      start = 1;
    } else if (cleaned.startsWith('+')) {
      start = 1;
    }

    final body = cleaned.substring(start);
    if (body.isEmpty) return null;

    var hasDigit = false;
    var dotCount = 0;
    for (int i = 0; i < body.length; i++) {
      final code = body.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        hasDigit = true;
      } else if (code == 46) {
        // '.'
        dotCount++;
        if (dotCount > 1) return null;
      } else {
        return null;
      }
    }
    if (!hasDigit) return null;

    return isNegative ? '-$body' : body;
  }

  /// Paste numeric text into the converter.
  /// Returns false without mutating state if the clipboard text is not a valid number.
  bool pasteText(String text, {bool allowNegative = false}) {
    if (!_isInitialized) return false;

    final sanitized = sanitizePasteText(text, allowNegative: allowNegative);
    if (sanitized == null) return false;

    final isNegative = sanitized.startsWith('-');
    final body = isNegative ? sanitized.substring(1) : sanitized;

    unit_converter_send_command(_converter!, UNIT_CMD_CLEAR);
    _switchedActive = false;

    for (int i = 0; i < body.length; i++) {
      final ch = body[i];
      if (ch == '.') {
        unit_converter_send_command(_converter!, UNIT_CMD_DECIMAL);
      } else {
        unit_converter_send_command(_converter!, ch.codeUnitAt(0) - 48);
      }
    }
    if (isNegative && allowNegative) {
      unit_converter_send_command(_converter!, UNIT_CMD_NEGATE);
    }
    _readCurrentValues();
    return true;
  }

  /// Send a clear command
  void sendClear() {
    if (!_isInitialized) return;

    unit_converter_send_command(_converter!, UNIT_CMD_CLEAR);
    _switchedActive = false;
    _readCurrentValues();
  }

  /// Read current values from the native converter
  void _readCurrentValues() {
    final fromBuffer = calloc<Char>(256);
    final toBuffer = calloc<Char>(256);
    try {
      final fromLength = unit_converter_get_from_value(
        _converter!,
        fromBuffer,
        256,
      );
      final toLength = unit_converter_get_to_value(_converter!, toBuffer, 256);

      _currentDisplay = fromLength > 0
          ? fromBuffer.cast<Utf8>().toDartString(length: fromLength)
          : '0';
      _returnDisplay = toLength > 0
          ? toBuffer.cast<Utf8>().toDartString(length: toLength)
          : '0';
    } finally {
      calloc.free(fromBuffer);
      calloc.free(toBuffer);
    }
  }

  /// Get the current from value (what user is typing)
  String getFromValue() {
    if (!_isInitialized) return '0';
    return _currentDisplay;
  }

  /// Get the current to value (conversion result)
  String getToValue() {
    if (!_isInitialized) return '0';
    return _returnDisplay;
  }

  /// Reset the converter
  void reset() {
    if (!_isInitialized) return;

    unit_converter_reset(_converter!);
    _switchedActive = false;
    _currentDisplay = '0';
    _returnDisplay = '0';
  }

  /// Parse a formatted suggested value string (handling commas/spaces) to double?
  static double? parseSuggestedValue(String raw) {
    final normalized = raw.replaceAll(',', '').replaceAll(' ', '').trim();
    return double.tryParse(normalized);
  }

  /// Get suggested values from the converter
  /// Returns a list of maps containing 'value', 'unit', 'unitId', and 'isWhimsical' for each suggestion
  List<Map<String, dynamic>> getSuggestedValues() {
    if (!_isInitialized) return const [];

    final suggestions = <Map<String, dynamic>>[];
    final count = unit_converter_get_suggested_count(_converter!);

    for (int i = 0; i < count; i++) {
      final valueBuffer = calloc<Char>(256);
      final unitBuffer = calloc<Char>(256);

      try {
        // result is the unitId, not length!
        final unitId = unit_converter_get_suggested_value(
          _converter!,
          i,
          valueBuffer,
          256,
          unitBuffer,
          256,
        );

        if (unitId < 0) continue;

        final value = valueBuffer.cast<Utf8>().toDartString().trim();
        final unit = unitBuffer.cast<Utf8>().toDartString();
        if (value.isEmpty) continue;

        // 解析前剔除千位分隔符，避免 >= 1,000 的建议值被误判为 0 而丢弃
        final valueNum = parseSuggestedValue(value);
        if (valueNum != null && valueNum == 0) continue;

        final isWhimsical =
            _whimsicalUnitIds.contains(unitId) || UnitIcons.isWhimsical(unitId);

        final localizedUnit = _l10n?.getByKey(unit) ?? unit;

        suggestions.add({
          'value': value,
          'valueNum': valueNum ?? 0.0,
          'unit': localizedUnit,
          'unitId': unitId,
          'isWhimsical': isWhimsical,
        });
      } catch (_) {
        continue;
      } finally {
        calloc.free(valueBuffer);
        calloc.free(unitBuffer);
      }
    }

    return suggestions;
  }

  /// 根据 l10n 实例刷新当前类别中所有单位的本地化名称
  void _localizeUnits() {
    if (_l10n == null || _currentCategory == null) return;
    for (final unit in _currentCategory!.units) {
      unit.localizedName = _l10n!.getByKey(unit.name);
      unit.localizedAbbreviation = _l10n!.getByKey(unit.abbreviation);
    }
  }
}
