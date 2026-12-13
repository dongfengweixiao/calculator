import 'dart:ui';

import 'package:wincalc_engine/wincalc_engine.dart';

import '../utils/unit_icons.dart';

/// Unit data model from the native converter
class ConverterUnit {
  final int id;
  final String name;
  final String abbreviation;
  final bool isWhimsical;

  /// 本地化后的单位名称
  String localizedName;

  /// 本地化后的单位缩写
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

/// Unit converter service wrapping `wincalc_engine 0.1.0`'s high-level [UnitConverter].
class UnitConverterService {
  static const int maxInputDigits = 15;

  UnitConverter? _converter;
  ConverterCategory? _currentCategory;

  /// Current category metadata indexed by localized unit name (including whimsical units)
  /// so suggested values returned by [UnitConverter.getSuggestedValue] resolve their ID/icon.
  final Map<String, ({int id, bool isWhimsical})> _unitMetaByName = {};

  ConverterUnit? _fromType;
  ConverterUnit? _toType;

  String _currentDisplay = '0';
  String _returnDisplay = '0';

  Locale? _locale;

  /// Whether the converter is initialized
  bool get isInitialized => _converter != null && !_converter!.isDisposed;

  /// Current category
  ConverterCategory? get currentCategory => _currentCategory;

  /// Current from unit
  ConverterUnit? get fromUnit => _fromType;

  /// Current to unit
  ConverterUnit? get toUnit => _toType;

  /// Whether the active category supports negative values (from engine)
  bool get supportsNegative =>
      isInitialized && _converter!.currentCategorySupportsNegative;

  /// 设置本地化区域，并刷新当前类别的单位本地化名称与元数据索引
  void setLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    final conv = _converter;
    if (conv != null && !conv.isDisposed) {
      conv.setLocaleFromLocale(locale);
      _refreshLocalizedNames();
    }
  }

  /// Initialize the converter with a specific category and optional saved unit IDs
  void initialize({
    int categoryId = 11,
    int? initialFromUnitId,
    int? initialToUnitId,
    Locale? locale,
  }) {
    if (isInitialized) {
      dispose();
    }
    final conv = UnitConverter();
    _converter = conv;
    if (locale != null) {
      _locale = locale;
    }
    if (_locale != null) {
      conv.setLocaleFromLocale(_locale!);
    }
    _setCategory(
      categoryId,
      initialFromUnitId: initialFromUnitId,
      initialToUnitId: initialToUnitId,
    );
  }

  /// Dispose the converter
  void dispose() {
    _converter?.dispose();
    _converter = null;
    _currentCategory = null;
    _unitMetaByName.clear();
    _fromType = null;
    _toType = null;
  }

  void _setCategory(
    int categoryId, {
    int? initialFromUnitId,
    int? initialToUnitId,
  }) {
    final conv = _converter;
    if (conv == null || conv.isDisposed) {
      throw StateError('UnitConverterService not initialized');
    }

    conv.setCategory(categoryId);
    final units = _loadUnitsForCurrentCategory();
    _currentCategory = ConverterCategory(
      id: categoryId,
      name: _getCategoryName(categoryId),
      units: units,
    );

    if (units.isNotEmpty) {
      final engineFromId = conv.fromUnit;
      final engineToId = conv.toUnit;

      ConverterUnit? findById(int? id) {
        if (id == null) return null;
        for (final u in units) {
          if (u.id == id) return u;
        }
        return null;
      }

      final chosenFrom =
          findById(initialFromUnitId) ?? findById(engineFromId) ?? units[0];
      final chosenTo =
          findById(initialToUnitId) ??
          findById(engineToId) ??
          (units.length > 1 ? units[1] : units[0]);

      _fromType = chosenFrom;
      _toType = chosenTo;

      if (chosenFrom.id != engineFromId) {
        conv.setFromUnit(chosenFrom.id);
      }
      if (chosenTo.id != engineToId) {
        conv.setToUnit(chosenTo.id);
      }

      _readCurrentValues();
    }
  }

  String _getCategoryName(int categoryId) {
    final conv = _converter;
    if (conv == null || conv.isDisposed) return 'Unknown';
    final count = conv.categoryCount;
    for (int i = 0; i < count; i++) {
      if (conv.getCategoryId(i) == categoryId) {
        return conv.getCategoryName(i);
      }
    }
    return 'Unknown';
  }

  List<ConverterUnit> _loadUnitsForCurrentCategory() {
    final conv = _converter!;
    final units = <ConverterUnit>[];
    _unitMetaByName.clear();

    final count = conv.unitCount;
    for (int i = 0; i < count; i++) {
      final id = conv.getUnitId(i);
      final name = conv.getUnitName(i);
      final abbr = conv.getUnitAbbreviation(i);
      final isWhimsical = conv.isUnitWhimsical(i) || UnitIcons.isWhimsical(id);

      _unitMetaByName[name] = (id: id, isWhimsical: isWhimsical);

      if (isWhimsical) continue;

      units.add(
        ConverterUnit(
          id: id,
          name: name,
          abbreviation: abbr,
          isWhimsical: false,
        ),
      );
    }

    return units;
  }

  void _refreshLocalizedNames() {
    final conv = _converter;
    final category = _currentCategory;
    if (conv == null || conv.isDisposed || category == null) return;

    _unitMetaByName.clear();
    final unitById = {for (final u in category.units) u.id: u};
    final count = conv.unitCount;
    for (int i = 0; i < count; i++) {
      final id = conv.getUnitId(i);
      final name = conv.getUnitName(i);
      final abbr = conv.getUnitAbbreviation(i);
      final isWhimsical = conv.isUnitWhimsical(i) || UnitIcons.isWhimsical(id);
      _unitMetaByName[name] = (id: id, isWhimsical: isWhimsical);

      final existing = unitById[id];
      if (existing != null) {
        existing.localizedName = name;
        existing.localizedAbbreviation = abbr;
      }
    }
  }

  /// Set the current unit selections.
  /// Only updates the changed unit(s) so native `m_switchedActive` is set strictly
  /// when the source (`from`) unit changes, matching Microsoft Calculator.
  void setUnits({required int fromUnitId, required int toUnitId}) {
    final conv = _converter;
    final category = _currentCategory;
    if (conv == null || conv.isDisposed || category == null) return;

    final prevFromId = _fromType?.id;
    final prevToId = _toType?.id;

    _fromType = category.units.firstWhere((u) => u.id == fromUnitId);
    _toType = category.units.firstWhere((u) => u.id == toUnitId);

    if (fromUnitId != prevFromId) {
      conv.setFromUnit(fromUnitId);
    }
    if (toUnitId != prevToId) {
      conv.setToUnit(toUnitId);
    }

    _readCurrentValues();
  }

  /// Switch active field using `wincalc_engine 0.1.0`'s fixed `swapUnits()`,
  /// which forwards the current target value and recalculates suggested values.
  void switchActive() {
    final conv = _converter;
    if (conv == null || conv.isDisposed) return;

    conv.swapUnits();

    final tempUnit = _fromType;
    _fromType = _toType;
    _toType = tempUnit;

    _readCurrentValues();
  }

  /// Send a digit command to the converter (native engine handles `m_switchedActive`)
  void sendDigit(int digit) {
    final conv = _converter;
    if (conv == null || conv.isDisposed) return;
    if (digit < 0 || digit > 9) return;

    conv.sendCommand(digit);
    _readCurrentValues();
  }

  /// Send a decimal point command
  void sendDecimal() {
    final conv = _converter;
    if (conv == null || conv.isDisposed) return;

    conv.sendCommand(UNIT_CMD_DECIMAL);
    _readCurrentValues();
  }

  /// Send a negate command (native engine preserves value without clearing on negate)
  void sendNegate() {
    final conv = _converter;
    if (conv == null || conv.isDisposed) return;

    conv.sendCommand(UNIT_CMD_NEGATE);
    _readCurrentValues();
  }

  /// Send a backspace command
  void sendBackspace() {
    final conv = _converter;
    if (conv == null || conv.isDisposed) return;

    conv.sendCommand(UNIT_CMD_BACKSPACE);
    _readCurrentValues();
  }

  /// Send a clear command
  void sendClear() {
    final conv = _converter;
    if (conv == null || conv.isDisposed) return;

    conv.sendCommand(UNIT_CMD_CLEAR);
    _readCurrentValues();
  }

  /// Validate and normalize numeric text suitable for the unit converter.
  /// Supports Unicode minus `\u2212`, strips commas/spaces/trailing `=`,
  /// enforces the 15-digit input limit, and rejects invalid text.
  static String? sanitizePasteText(String text, {bool allowNegative = false}) {
    final cleaned = text
        .replaceAll('\u2212', '-')
        .replaceAll(RegExp(r'[\s,]'), '')
        .replaceFirst(RegExp(r'=$'), '')
        .trim();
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

    var digitCount = 0;
    var dotCount = 0;
    for (int i = 0; i < body.length; i++) {
      final code = body.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        digitCount++;
      } else if (code == 46) {
        dotCount++;
        if (dotCount > 1) return null;
      } else {
        return null;
      }
    }
    if (digitCount == 0 || digitCount > maxInputDigits) return null;

    return isNegative ? '-$body' : body;
  }

  /// Paste numeric text into the converter.
  /// Returns false without mutating state if the clipboard text is not a valid number.
  bool pasteText(String text, {bool allowNegative = false}) {
    final conv = _converter;
    if (conv == null || conv.isDisposed) return false;

    final sanitized = sanitizePasteText(text, allowNegative: allowNegative);
    if (sanitized == null) return false;

    final isNegative = sanitized.startsWith('-');
    final body = isNegative ? sanitized.substring(1) : sanitized;

    conv.sendCommand(UNIT_CMD_CLEAR);

    for (int i = 0; i < body.length; i++) {
      final ch = body[i];
      if (ch == '.') {
        conv.sendCommand(UNIT_CMD_DECIMAL);
      } else {
        conv.sendCommand(ch.codeUnitAt(0) - 48);
      }
    }
    if (isNegative && allowNegative) {
      conv.sendCommand(UNIT_CMD_NEGATE);
    }
    _readCurrentValues();
    return true;
  }

  void _readCurrentValues() {
    final conv = _converter!;
    final from = conv.fromValue;
    final to = conv.toValue;
    _currentDisplay = from.isNotEmpty ? from : '0';
    _returnDisplay = to.isNotEmpty ? to : '0';
  }

  String getFromValue() => isInitialized ? _currentDisplay : '0';
  String getToValue() => isInitialized ? _returnDisplay : '0';

  /// Parse a formatted suggested value string (handling commas/spaces) to double?
  static double? parseSuggestedValue(String raw) {
    final normalized = raw.replaceAll(',', '').replaceAll(' ', '').trim();
    return double.tryParse(normalized);
  }

  /// Get suggested values ordered like Microsoft Calculator:
  /// regular unit suggestions first, followed by at most 1 whimsical unit at the end.
  List<Map<String, dynamic>> getSuggestedValues() {
    final conv = _converter;
    if (conv == null || conv.isDisposed) return const [];

    final regular = <Map<String, dynamic>>[];
    Map<String, dynamic>? bestWhimsical;
    final count = conv.suggestedCount;

    for (int i = 0; i < count; i++) {
      final (rawValue, localizedUnit) = conv.getSuggestedValue(i);
      final value = rawValue.trim();
      if (value.isEmpty) continue;

      final valueNum = parseSuggestedValue(value);
      if (valueNum != null && valueNum == 0) continue;

      final meta = _unitMetaByName[localizedUnit];
      final unitId = meta?.id ?? -1;
      final isWhimsical =
          (meta?.isWhimsical ?? false) || UnitIcons.isWhimsical(unitId);

      final entry = <String, dynamic>{
        'value': value,
        'valueNum': valueNum ?? 0.0,
        'unit': localizedUnit,
        'unitId': unitId,
        'isWhimsical': isWhimsical,
      };

      if (isWhimsical) {
        bestWhimsical ??= entry;
      } else {
        regular.add(entry);
      }
    }

    if (bestWhimsical != null) {
      regular.add(bestWhimsical);
    }
    return regular;
  }
}
