import 'package:flutter_it/flutter_it.dart';
import 'package:github/github.dart';
import 'package:nativeapi_flutter/nativeapi_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app/always_on_top_controller.dart';
import 'app/app_model.dart';
import 'app/view/routing_manager.dart';
import 'app/window_size_to_settings_listener.dart';
import 'app_config.dart';
import 'common/page_ids.dart';
import 'core/services/calculator_service.dart';
import 'features/calculators/calculator_model.dart';
import 'settings/app_preferences.dart';
import 'settings/settings_model.dart';
import 'settings/settings_service.dart';
import 'settings/shared_preferences_keys.dart';
import 'settings/view/licenses_dialog.dart';

void _syncCalculatorForPage(
  String pageId,
  CalculatorModel calcModel,
  AppPreferences prefs,
) {
  // 持久化最近使用的主页面（排除设置页）
  if (PageIDs.replacers.contains(pageId)) {
    prefs.setString(SPKeys.selectedPage, pageId);
  }

  // 离开标准计算器时自动退出置顶紧凑模式
  if (pageId != PageIDs.standard && calcModel.isAlwaysOnTop) {
    calcModel.setAlwaysOnTop(false);
  }

  switch (pageId) {
    case PageIDs.standard:
      calcModel.setMode(CalculatorMode.standard);
    case PageIDs.scientific:
      calcModel.setMode(CalculatorMode.scientific);
    case PageIDs.programmer:
      calcModel.setMode(CalculatorMode.programmer);
  }
}

void _configureMainWindow(Window window, AppPreferences prefs) {
  window.titleBarStyle = TitleBarStyle.hidden;
  window.isVisibleInTaskbar = true;
  window.minimumSize = AlwaysOnTopController.minNormalSize.toNative();
  // 在窗口首次展示前恢复上次保存的尺寸/最大化/全屏状态，消除启动尺寸闪烁
  WindowSizeToSettingsListener.restoreSavedGeometry(
    preferences: prefs,
    window: window,
  );
}

/// Registers all Services, ViewModels and external dependencies
void registerDependencies() {
  di
    ..registerSingleton<AppPreferences>(
      NativeAppPreferences(),
      dispose: (p) => p.dispose(),
    )
    ..registerSingletonAsync<PackageInfo>(PackageInfo.fromPlatform)
    ..registerSingleton<SettingsService>(
      SettingsService(preferences: di<AppPreferences>()),
      dispose: (s) async => s.dispose(),
    );

  if (AppConfig.windowManagerImplemented) {
    final prefs = di<AppPreferences>();
    di
      ..registerSingleton<WindowSizeToSettingsListener>(
        WindowSizeToSettingsListener.register(
          preferences: prefs,
          onWindowReady: (window) => _configureMainWindow(window, prefs),
        ),
        dispose: (s) => s.dispose(),
      )
      ..registerSingleton<AlwaysOnTopController>(
        AlwaysOnTopController(
          preferences: prefs,
          sizeListener: di<WindowSizeToSettingsListener>(),
        ),
      );
  }

  di
    ..registerSingleton<SettingsModel>(
      SettingsModel(service: di<SettingsService>()),
      dispose: (s) => s.dispose(),
    )
    ..registerSingletonAsync<AppModel>(
      () async {
        return AppModel(
          packageInfo: di<PackageInfo>(),
          gitHub: GitHub(),
        );
      },
      dependsOn: [PackageInfo],
      dispose: (s) => s.dispose(),
    )
    ..registerSingleton<LicenseStore>(LicenseStore())
    // 注册 CalculatorService 并由 DI 管理原生实例释放
    ..registerSingleton<CalculatorService>(
      CalculatorService(),
      dispose: (s) => s.dispose(),
    )
    ..registerSingleton<CalculatorModel>(
      CalculatorModel(
        service: di<CalculatorService>(),
        ownsService: false,
        onAlwaysOnTopChanged: AppConfig.windowManagerImplemented
            ? (enable) => di<AlwaysOnTopController>().setAlwaysOnTop(enable)
            : null,
      ),
      dispose: (s) => s.dispose(),
    )
    ..registerSingleton<RoutingManager>(
      () {
        final prefs = di<AppPreferences>();
        final calcModel = di<CalculatorModel>();
        final initialPage = prefs.getString(SPKeys.selectedPage);
        final manager = RoutingManager(
          initialPageId: initialPage,
          onPageChanged: (pageId) =>
              _syncCalculatorForPage(pageId, calcModel, prefs),
        );
        // 初始化时将引擎模式对齐至恢复的页面
        final resolvedPage = manager.selectedPageId;
        if (resolvedPage != null) {
          _syncCalculatorForPage(resolvedPage, calcModel, prefs);
        }
        return manager;
      }(),
      dispose: (s) => s.dispose(),
    );
}
