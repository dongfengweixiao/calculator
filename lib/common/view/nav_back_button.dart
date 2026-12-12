import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/view/routing_manager.dart';
import '../../settings/settings_model.dart';

class NavBackButton extends StatelessWidget {
  const NavBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    void onTap() {
      di<SettingsModel>().scrollIndex = 0;
      di<RoutingManager>().pop();
    }

    return Center(child: BackButton(onPressed: onTap));
  }
}
