import 'package:material_ui/material_ui.dart';

import 'app_title_bar.dart';
import 'master_detail_page.dart';

class DesktopHomePage extends StatelessWidget {
  const DesktopHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Column(
        children: [
          AppTitleBar(),
          Expanded(child: MasterDetailPage()),
        ],
      ),
    );
  }
}
