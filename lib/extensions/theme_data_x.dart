import 'package:material_ui/material_ui.dart';

extension ColorScaleX on Color {
  Color scale({
    double hue = 0,
    double saturation = 0,
    double lightness = 0,
    double alpha = 0,
  }) {
    final hsl = HSLColor.fromColor(this);
    return hsl
        .withHue((hsl.hue + hue) % 360)
        .withSaturation((hsl.saturation + saturation).clamp(0.0, 1.0))
        .withLightness((hsl.lightness + lightness).clamp(0.0, 1.0))
        .withAlpha((hsl.alpha + alpha).clamp(0.0, 1.0))
        .toColor();
  }
}

extension ColorSchemeX on ColorScheme {
  bool get isDark => brightness == Brightness.dark;
  bool get isLight => brightness == Brightness.light;
}

extension ThemeDataX on ThemeData {
  bool get isLight => brightness == Brightness.light;
  Color get contrastyPrimary =>
      colorScheme.primary.scale(lightness: isLight ? -0.3 : 0.3, saturation: 1);

  TextStyle? get pageHeaderStyle => textTheme.headlineLarge?.copyWith(
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.proportional,
    fontSize: 25,
    color: colorScheme.onSurface.withValues(alpha: 0.9),
  );

  TextStyle? get pageHeaderDescription =>
      textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500);

  TextStyle? get pageHeaderSubtitleStyle =>
      textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500);
}
