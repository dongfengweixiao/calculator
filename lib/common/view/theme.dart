import 'package:chinese_font_library/chinese_font_library.dart';
import 'package:material_ui/material_ui.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/target_platform_x.dart';
import '../../extensions/theme_data_x.dart';
import 'ui_constants.dart';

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

ThemeData createLightTheme({required Color color}) {
  final base = ColorScheme.fromSeed(
    seedColor: color,
    brightness: Brightness.light,
  );
  final colorScheme = base.copyWith(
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

Color getPlayerBg(Color? surfaceTintColor, Color fallbackColor) {
  if (surfaceTintColor != null) {
    return Color.alphaBlend(
      surfaceTintColor.withValues(alpha: 0.15),
      fallbackColor,
    );
  } else {
    return fallbackColor;
  }
}

const alphabetColors = {
  'A': Colors.red,
  'B': Colors.orange,
  'C': Colors.yellow,
  'D': Colors.green,
  'E': Colors.teal,
  'F': Colors.blue,
  'G': Colors.indigo,
  'H': Colors.purple,
  'I': Colors.pink,
  'J': Colors.deepOrange,
  'K': Colors.deepPurple,
  'L': Colors.cyan,
  'M': Colors.lightGreen,
  'N': Colors.lime,
  'O': Colors.amber,
  'P': Colors.brown,
  'Q': Colors.blueAccent,
  'R': Colors.blueGrey,
  'S': Colors.lightGreenAccent,
  'T': Colors.greenAccent,
  'U': Colors.pinkAccent,
  'V': Colors.purpleAccent,
  'W': Colors.amberAccent,
  'X': Colors.indigoAccent,
  'Y': Colors.cyanAccent,
  'Z': Colors.deepOrangeAccent,
};

Color getAlphabetColor(String text, [Color fallBackColor = Colors.black]) {
  final letter = text.isEmpty ? null : text[0];
  return alphabetColors[letter?.toUpperCase()] ?? fallBackColor;
}

double get searchBarWidth =>
    isMobile ? kMobileSearchBarWidth : kDesktopSearchBarWidth;

double get sideBarImageSize => 38;

double get progressStrokeWidth => 3.0;

ButtonStyle translucentIconButtonStyle(ColorScheme colorScheme) =>
    IconButton.styleFrom(
      shape: const CircleBorder(),
      backgroundColor: colorScheme.outline.withAlpha(80),
      foregroundColor: colorScheme.onSurface,
      hoverColor: colorScheme.primary.withAlpha(80),
      focusColor: colorScheme.primary.withAlpha(80),
    );

ButtonStyle tonedIconButtonStyle(ColorScheme colorScheme) =>
    IconButton.styleFrom(
      shape: const CircleBorder(),
      backgroundColor: colorScheme.outline.scale(
        lightness: colorScheme.isLight ? 0.4 : -0.1,
      ),
      foregroundColor: colorScheme.primary,
      hoverColor: colorScheme.primary.withAlpha(80),
      focusColor: colorScheme.primary.withAlpha(80),
    );

EdgeInsets get filterPanelPadding =>
    EdgeInsets.only(top: isMobile ? 10 : 0, bottom: 10);

double get chipHeight => isMobile ? 40 : 34.0;

EdgeInsets get audioTilePadding => kAudioTilePadding;

SliverGridDelegate get audioCardGridDelegate =>
    isMobile ? kMobileAudioCardGridDelegate : kAudioCardGridDelegate;

EdgeInsets get appBarSingleActionSpacing => isMacOS
    ? const EdgeInsets.only(right: 5, left: 5)
    : EdgeInsets.only(right: 10, left: isMobile ? 0 : kLargestSpace);

EdgeInsets get mainPageIconPadding => kMainPageIconPadding;

double get audioCardDimension => kAudioCardDimension - (isMobile ? 15 : 0);

double get bottomPlayerDefaultHeight => isMobile ? 76.0 : 90.0;

double get navigationBarHeight => bottomPlayerDefaultHeight;

double? get bottomPlayerPageGap => isMobile
    ? bottomPlayerDefaultHeight + navigationBarHeight + kLargestSpace
    : null;

EdgeInsets get playerTopControlsPadding => EdgeInsets.only(
  right: kLargestSpace,
  top: isMacOS
      ? 0
      : isMobile
      ? 2 * kLargestSpace
      : kLargestSpace,
);

NavigationBarThemeData navigationBarTheme({required ThemeData theme}) =>
    theme.navigationBarTheme.copyWith(
      iconTheme: WidgetStatePropertyAll(
        theme.iconTheme.copyWith(size: 18, applyTextScaling: true),
      ),
    );

List<Widget> space({
  double widthGap = kSmallestSpace,
  double heightGap = kSmallestSpace,
  required Iterable<Widget> children,
  bool expandAll = false,
}) => children
    .expand((item) sync* {
      yield SizedBox(width: widthGap, height: heightGap);
      if (expandAll) {
        yield Expanded(child: item);
      } else {
        yield item;
      }
    })
    .skip(1)
    .toList();

ButtonStyle getTextFieldSuffixStyle(BuildContext context, bool isLast) =>
    IconButton.styleFrom(
      fixedSize: Size.square(context.buttonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: isLast
            ? BorderRadius.only(
                topRight: Radius.circular(context.buttonRadius),
                bottomRight: Radius.circular(context.buttonRadius),
              )
            : BorderRadius.zero,
      ),
    );

ButtonStyle getTextFieldPrefixStyle(BuildContext context, int index) =>
    IconButton.styleFrom(
      fixedSize: Size.square(context.buttonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: index == 0
            ? BorderRadius.only(
                topLeft: Radius.circular(context.buttonRadius),
                bottomLeft: Radius.circular(context.buttonRadius),
              )
            : BorderRadius.zero,
      ),
    );
