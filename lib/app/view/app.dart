import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_theme/system_theme.dart';

import '../../common/view/ui_constants.dart';
import '../../settings/settings_model.dart';
import 'desktop_calculator_app.dart';

/// 应用生命周期级的系统强调色监听容器
///
/// 规避 `system_theme` 的 `SystemThemeBuilder` 在每次 build 时重新创建
/// `EventChannel.receiveBroadcastStream()` 导致 Windows 端取消旧流时抛出
/// `PlatformException(error, No active stream to cancel)` 的问题。
class _SystemAccentHolder {
  _SystemAccentHolder._();

  static final ValueNotifier<Color> notifier = ValueNotifier<Color>(
    SystemTheme.accentColor.accent,
  );
  static bool _initialized = false;

  static void ensureListening() {
    if (_initialized) return;
    _initialized = true;
    notifier.value = SystemTheme.accentColor.accent;
    if (!defaultTargetPlatform.supportsListeningToAccentColorChanges) return;
    // 应用生命周期级单一订阅，刻意不随 Widget 重建取消，避免 Windows 端重复 cancel 报错
    SystemTheme.onChange.listen(
      (accent) {
        notifier.value = accent.accent;
      },
      onError: (_) {},
    );
  }
}

class MaterialCalculatorApp extends StatefulWidget
    with WatchItStatefulWidgetMixin {
  const MaterialCalculatorApp({super.key});

  @override
  State<MaterialCalculatorApp> createState() => _MaterialCalculatorAppState();
}

class _MaterialCalculatorAppState extends State<MaterialCalculatorApp> {
  @override
  void initState() {
    super.initState();
    _SystemAccentHolder.ensureListening();
  }

  @override
  Widget build(BuildContext context) {
    final useCustomThemeColor = watchPropertyValue(
      (SettingsModel m) => m.useCustomThemeColor,
    );
    final customThemeColor = watchPropertyValue(
      (SettingsModel m) => m.customThemeColor,
    );

    if (useCustomThemeColor) {
      final color = customThemeColor != null
          ? Color(customThemeColor)
          : kCalculatorAppDefaultColor;
      return DesktopCalculatorApp(accent: color);
    }

    return ValueListenableBuilder<Color>(
      valueListenable: _SystemAccentHolder.notifier,
      builder: (context, systemAccent, _) {
        return DesktopCalculatorApp(accent: systemAccent);
      },
    );
  }
}
