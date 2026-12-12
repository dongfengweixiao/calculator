import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wincalc_engine/wincalc_engine.dart';

import '../../app_config.dart';
import '../../common/page_ids.dart';
import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../core/services/input/keyboard_handler.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../../settings/settings_model.dart';
import 'create_master_items.dart';
import 'mobile_page.dart';
import 'routing_manager.dart';

class MobileCalculatorApp extends StatelessWidget with WatchItMixin {
  const MobileCalculatorApp({super.key, this.accent});

  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final themeIndex = watchPropertyValue((SettingsModel m) => m.themeIndex);
    final color = accent ?? kCalculatorAppDefaultColor;
    final routingManager = di<RoutingManager>();
    final darkTheme = createDarkTheme(color: color);

    return MaterialApp(
      navigatorKey: routingManager.masterNavigatorKey,
      navigatorObservers: [routingManager, KeyboardHandler.popupRouteTracker],
      initialRoute: routingManager.selectedPageId ?? PageIDs.standard,
      onGenerateRoute: (settings) {
        final masterItems = getAllMasterItems();
        final page =
            (masterItems.firstWhereOrNull(
                      (e) => e.pageId == settings.name && !e.isTitle,
                    ) ??
                    masterItems.firstWhere(
                      (e) => e.pageId == PageIDs.standard,
                    ))
                .pageBuilder(context);

        return PageRouteBuilder(
          settings: settings,
          maintainState: false,
          pageBuilder: (_, _, _) => MobilePage(page: page),
        );
      },
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.values[themeIndex],
      theme: createLightTheme(color: color),
      darkTheme: darkTheme.copyWith(
        appBarTheme: darkTheme.appBarTheme.copyWith(
          backgroundColor: Colors.black,
        ),
        colorScheme: darkTheme.colorScheme.copyWith(surface: Colors.black),
        scaffoldBackgroundColor: Colors.black,
      ),
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
        WincalcLocalizations.delegate,
      ],
      supportedLocales: supportedLocales,
      onGenerateTitle: (context) => AppConfig.appTitle,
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
