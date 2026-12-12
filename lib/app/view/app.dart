import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_theme/system_theme.dart';

import '../../extensions/target_platform_x.dart';
import '../../settings/settings_model.dart';
import 'desktop_calculator_app.dart';
import 'mobile_calculator_app.dart';

class MaterialCalculatorApp extends StatelessWidget with WatchItMixin {
  const MaterialCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    final useCustomThemeColor = watchPropertyValue(
      (SettingsModel m) => m.useCustomThemeColor,
    );
    final customThemeColor = watchPropertyValue(
      (SettingsModel m) => m.customThemeColor,
    );

    return SystemThemeBuilder(
      builder: (context, accent) {
        final color = customThemeColor != null && useCustomThemeColor
            ? Color(customThemeColor)
            : accent.accent;

        return isMobile
            ? MobileCalculatorApp(accent: color)
            : DesktopCalculatorApp(accent: color);
      },
    );
  }
}
