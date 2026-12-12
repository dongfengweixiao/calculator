import 'package:material_ui/material_ui.dart';
import 'package:flutter_it/flutter_it.dart';

import '../app_model.dart';
import 'app_title_bar.dart';
import 'master_detail_page.dart';

class DesktopHomePage extends StatefulWidget with WatchItStatefulWidgetMixin {
  const DesktopHomePage({super.key});

  @override
  State<DesktopHomePage> createState() => _DesktopHomePageState();
}

class _DesktopHomePageState extends State<DesktopHomePage> {
  @override
  Widget build(BuildContext context) {
    final isInFullWindowMode = watchPropertyValue(
      (AppModel m) => m.fullWindowMode ?? false,
    );

    return Scaffold(
      body: Column(
        children: [
          const AppTitleBar(),
          Expanded(
            child: isInFullWindowMode
                ? const Center(child: Text('Full Window Mode'))
                : const MasterDetailPage(),
          ),
        ],
      ),
    );
  }
}
