import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_theme/system_theme.dart';

import 'app/android_platform_bridge.dart';
import 'app/view/calculator_app.dart';
import 'app/view/splash_screen.dart';
import 'common/view/ui_constants.dart';
import 'extensions/target_platform_x.dart';
import 'register.dart';
import 'settings/app_preferences.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemTheme.fallbackColor = kCalculatorAppDefaultColor;
  if (isWindows || isMacOS || isAndroid) {
    try {
      await SystemTheme.accentColor.load();
    } catch (_) {
      // 忽略系统强调色读取失败，回退至默认强调色
    }
  }

  AppPreferences? preferences;
  if (isAndroid) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    final results = await Future.wait<Object?>([
      AndroidAppPreferences.create(),
      AndroidPlatformBridge.loadAppVersion(),
    ]);
    preferences = results[0] as AppPreferences?;
  }

  try {
    registerDependencies(preferences: preferences);
  } catch (error) {
    runApp(
      SplashScreen(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SelectableText(error.toString()),
          ),
        ),
      ),
    );
    return;
  }

  runApp(const CalculatorApp());
}
