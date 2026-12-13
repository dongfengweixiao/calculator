import 'package:material_ui/material_ui.dart';
import 'package:nativeapi_flutter/nativeapi_flutter.dart';

import '../../app_config.dart';
import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/target_platform_x.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../native_window_helper.dart';
import 'app_title_bar.dart';
import 'linux_rounded_window_frame.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.body});

  final Widget? body;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: createLightTheme(color: kCalculatorAppDefaultColor),
      darkTheme: createDarkTheme(color: kCalculatorAppDefaultColor),
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: supportedLocales,
      builder: (context, child) =>
          LinuxRoundedWindowFrame(child: child ?? const SizedBox.shrink()),
      home: Scaffold(
        body: Column(
          children: [
            if (AppConfig.windowManagerImplemented && (isWindows || isLinux))
              const _SplashTitleBar(),
            Expanded(
              child:
                  body ??
                  const Center(
                    child: SingleChildScrollView(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator.adaptive(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 启动/初始化错误阶段使用的轻量标题栏（不依赖 DI，确保异常态仍可拖拽与关闭窗口）
class _SplashTitleBar extends StatelessWidget {
  const _SplashTitleBar();

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return SizedBox(
      height: AppTitleBar.height,
      child: Row(
        children: [
          Expanded(
            child: DragToMoveArea(child: const SizedBox.expand()),
          ),
          IconButton(
            onPressed: () {
              final window = resolveCurrentWindow();
              window?.close();
              window?.dispose();
            },
            icon: Icon(Icons.close_rounded, size: 16, color: fg),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(
              width: 46,
              height: AppTitleBar.height,
            ),
          ),
        ],
      ),
    );
  }
}
