import 'package:flutter_it/flutter_it.dart';
import 'package:github/github.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import 'app/always_on_top_controller.dart';
import 'app/app_model.dart';
import 'app/view/routing_manager.dart';
import 'app/window_size_to_settings_listener.dart';
import 'app_config.dart';
import 'common/page_ids.dart';
import 'core/services/calculator_service.dart';
import 'features/calculators/calculator_model.dart';
import 'settings/settings_model.dart';
import 'settings/settings_service.dart';
import 'settings/shared_preferences_keys.dart';
import 'settings/view/licenses_dialog.dart';

void _syncCalculatorForPage(
  String pageId,
  CalculatorModel calcModel,
  SharedPreferences sp,
) {
  // 持久化最近使用的主页面（排除设置页）
  if (PageIDs.replacers.contains(pageId)) {
    sp.setString(SPKeys.selectedPage, pageId);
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

/// Registers all Services, ViewModels and external dependencies
void registerDependencies() {
  di
    ..registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance)
    ..registerSingletonAsync<PackageInfo>(PackageInfo.fromPlatform)
    ..registerSingletonAsync<SettingsService>(
      () async {
        return SettingsService(sharedPreferences: di<SharedPreferences>());
      },
      dependsOn: [SharedPreferences],
      dispose: (s) async => s.dispose(),
    );

  if (AppConfig.windowManagerImplemented) {
    di
      ..registerSingletonAsync<WindowManager>(() async {
        final wm = WindowManager.instance;
        await wm.ensureInitialized();
        await wm.waitUntilReadyToShow(
          const WindowOptions(
            backgroundColor: Colors.transparent,
            minimumSize: AlwaysOnTopController.minNormalSize,
            skipTaskbar: false,
            titleBarStyle: TitleBarStyle.hidden,
          ),
          () async {
            // 在窗口展示前先恢复上次保存的尺寸/最大化/全屏状态，消除启动尺寸闪烁
            await WindowSizeToSettingsListener.restoreSavedGeometry(
              sharedPreferences: di<SharedPreferences>(),
              windowManager: wm,
            );
            await wm.show();
            await wm.focus();
          },
        );

        return wm;
      }, dependsOn: [SharedPreferences])
      ..registerSingletonAsync<WindowSizeToSettingsListener>(
        () async => WindowSizeToSettingsListener.register(
          sharedPreferences: di<SharedPreferences>(),
          windowManager: di<WindowManager>(),
        ),
        dispose: (s) => s.dispose(),
        dependsOn: [SharedPreferences, WindowManager],
      )
      ..registerSingletonWithDependencies<AlwaysOnTopController>(
        () => AlwaysOnTopController(
          windowManager: di<WindowManager>(),
          sharedPreferences: di<SharedPreferences>(),
          sizeListener: di<WindowSizeToSettingsListener>(),
        ),
        dependsOn: [
          WindowManager,
          SharedPreferences,
          WindowSizeToSettingsListener,
        ],
      );
  }

  di
    ..registerSingletonWithDependencies<SettingsModel>(
      () => SettingsModel(service: di<SettingsService>()),
      dependsOn: [SettingsService],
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
    ..registerSingletonWithDependencies<CalculatorModel>(
      () => CalculatorModel(
        service: di<CalculatorService>(),
        ownsService: false,
        onAlwaysOnTopChanged: AppConfig.windowManagerImplemented
            ? (enable) => di<AlwaysOnTopController>().setAlwaysOnTop(enable)
            : null,
      ),
      dependsOn: AppConfig.windowManagerImplemented
          ? [AlwaysOnTopController]
          : const [],
      dispose: (s) => s.dispose(),
    )
    ..registerSingletonWithDependencies<RoutingManager>(
      () {
        final sp = di<SharedPreferences>();
        final calcModel = di<CalculatorModel>();
        final initialPage = sp.getString(SPKeys.selectedPage);
        final manager = RoutingManager(
          initialPageId: initialPage,
          onPageChanged: (pageId) =>
              _syncCalculatorForPage(pageId, calcModel, sp),
        );
        // 初始化时将引擎模式对齐至恢复的页面
        final resolvedPage = manager.selectedPageId;
        if (resolvedPage != null) {
          _syncCalculatorForPage(resolvedPage, calcModel, sp);
        }
        return manager;
      },
      dependsOn: [SharedPreferences, CalculatorModel],
      dispose: (s) => s.dispose(),
    );
}
