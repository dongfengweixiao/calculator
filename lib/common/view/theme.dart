import 'package:chinese_font_library/chinese_font_library.dart';
import 'package:material_ui/material_ui.dart';

import '../../extensions/target_platform_x.dart';

extension _MaterialUiTextThemeChineseFont on TextTheme {
  TextTheme withSystemChineseFont(Brightness brightness) {
    final base =
        (brightness == Brightness.dark
                ? Typography.material2021().white
                : Typography.material2021().black)
            .apply(fontFamilyFallback: SystemChineseFont.fontFamilyFallback);
    return base.merge(this);
  }
}

Color _contrastingOnPrimary(Color color) =>
    ThemeData.estimateBrightnessForColor(color) == Brightness.dark
    ? Colors.white
    : Colors.black;

ThemeData createLightTheme({required Color color}) {
  final base = ColorScheme.fromSeed(
    seedColor: color,
    brightness: Brightness.light,
  );
  final colorScheme = base.copyWith(
    primary: color,
    onPrimary: _contrastingOnPrimary(color),
    surface: const Color(0xFFF3F3F3),
    surfaceContainerLowest: const Color(0xFFFFFFFF),
    surfaceContainerLow: const Color(0xFFFFFFFF),
    surfaceContainer: const Color(0xFFF9F9F9),
    surfaceContainerHigh: const Color(0xFFF9F9F9),
    surfaceContainerHighest: const Color(0xFFEAEAEA),
    outlineVariant: const Color(0x14000000),
  );
  return _buildThemeData(colorScheme);
}

ThemeData createDarkTheme({required Color color}) {
  final base = ColorScheme.fromSeed(
    seedColor: color,
    brightness: Brightness.dark,
  );
  final colorScheme = base.copyWith(
    primary: color,
    onPrimary: _contrastingOnPrimary(color),
    surface: const Color(0xFF202020),
    surfaceContainerLowest: const Color(0xFF1C1C1C),
    surfaceContainerLow: const Color(0xFF3B3B3B),
    surfaceContainer: const Color(0xFF2C2C2C),
    surfaceContainerHigh: const Color(0xFF323232),
    surfaceContainerHighest: const Color(0xFF3E3E3E),
    outlineVariant: const Color(0x18FFFFFF),
  );
  return _buildThemeData(colorScheme);
}

ThemeData _buildThemeData(ColorScheme colorScheme) {
  final isDark = colorScheme.brightness == Brightness.dark;
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.surface,
    splashFactory: NoSplash.splashFactory,
    hoverColor: isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.04),
    highlightColor: isDark
        ? Colors.white.withValues(alpha: 0.04)
        : Colors.black.withValues(alpha: 0.03),
    dividerTheme: DividerThemeData(
      color: isDark
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.black.withValues(alpha: 0.08),
      space: 1.0,
      thickness: 1.0,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: isDark
          ? const Color(0xFF2C2C2C)
          : const Color(0xFFF9F9F9),
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(8)),
      ),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
  );

  if (isLinux) {
    return base;
  }

  return base.copyWith(
    textTheme: base.textTheme.withSystemChineseFont(colorScheme.brightness),
    primaryTextTheme: base.primaryTextTheme.withSystemChineseFont(
      colorScheme.brightness,
    ),
  );
}
