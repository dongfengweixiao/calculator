import 'dart:ui';

import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wincalc_engine/wincalc_engine.dart';

import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../core/services/input/keyboard_handler.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../../settings/settings_model.dart';
import 'desktop_home_page.dart';
import 'linux_rounded_window_frame.dart';
import 'mouse_and_keyboard_command_wrapper.dart';

class DesktopCalculatorApp extends StatelessWidget with WatchItMixin {
  const DesktopCalculatorApp({super.key, this.accent});

  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final themeIndex = watchPropertyValue((SettingsModel m) => m.themeIndex);
    final color = accent ?? kCalculatorAppDefaultColor;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorObservers: [KeyboardHandler.popupRouteTracker],
      themeMode: ThemeMode.values[themeIndex],
      theme: createLightTheme(color: color),
      darkTheme: createDarkTheme(color: color),
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
        WincalcLocalizations.delegate,
      ],
      supportedLocales: supportedLocales,
      onGenerateTitle: (context) => context.l10n.appTitle,
      builder: (context, child) =>
          LinuxRoundedWindowFrame(child: child ?? const SizedBox.shrink()),
      home: const MouseAndKeyboardCommandWrapper(child: DesktopHomePage()),
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.mouse,
          PointerDeviceKind.touch,
          PointerDeviceKind.stylus,
          PointerDeviceKind.unknown,
          PointerDeviceKind.trackpad,
        },
      ),
    );
  }
}
