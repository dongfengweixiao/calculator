import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nativeapi_flutter/nativeapi_flutter.dart';

import '../../app_config.dart';
import '../../extensions/target_platform_x.dart';
import 'app_title_bar.dart';
import 'macos_menu_bar.dart';
import 'master_detail_page.dart';

class DesktopHomePage extends StatelessWidget {
  const DesktopHomePage({super.key, this.isDesktopOverride});

  /// 测试用覆盖开关，默认使用 [AppConfig.windowManagerImplemented]
  final bool? isDesktopOverride;

  @override
  Widget build(BuildContext context) {
    final isDesktopShell =
        isDesktopOverride ?? AppConfig.windowManagerImplemented;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconBrightness = isDark ? Brightness.light : Brightness.dark;

    final Widget body;
    if (isDesktopShell) {
      const desktopContent = Column(
        children: [
          AppTitleBar(),
          Expanded(child: MasterDetailPage()),
        ],
      );
      body = (isWindows || isLinux)
          ? const DragToResizeArea(resizeEdgeSize: 4, child: desktopContent)
          : desktopContent;
    } else {
      body = const SafeArea(child: MasterDetailPage());
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: iconBrightness,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: iconBrightness,
        systemNavigationBarContrastEnforced: false,
      ),
      child: MacOsMenuBar(child: Scaffold(body: body)),
    );
  }
}
