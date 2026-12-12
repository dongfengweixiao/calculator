import '../../l10n/app_localizations.dart';

/// 将 `wincalc_engine` 返回的英文错误字符串映射为本地化文案
String localizeCalculatorError(AppLocalizations l10n, String raw) {
  final normalized = raw.trim().toLowerCase();
  return switch (normalized) {
    'cannot divide by zero' => l10n.errorDivideByZero,
    'invalid input' => l10n.errorInvalidInput,
    'result is undefined' || 'result not defined' => l10n.errorResultUndefined,
    'overflow' => l10n.errorOverflow,
    'not enough memory' => l10n.errorNotEnoughMemory,
    _ => raw,
  };
}
