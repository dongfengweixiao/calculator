import 'package:material_ui/material_ui.dart';
import 'package:nativeapi_flutter/nativeapi_flutter.dart';

import '../../app_config.dart';
import '../../extensions/target_platform_x.dart';
import 'app_title_bar.dart';
import 'master_detail_page.dart';

class DesktopHomePage extends StatelessWidget {
  const DesktopHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    const content = Column(
      children: [
        AppTitleBar(),
        Expanded(child: MasterDetailPage()),
      ],
    );

    return Scaffold(
      body: AppConfig.windowManagerImplemented && (isWindows || isLinux)
          ? const DragToResizeArea(resizeEdgeSize: 4, child: content)
          : content,
    );
  }
}
