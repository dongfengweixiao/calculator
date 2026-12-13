import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/view/routing_manager.dart';

class NavBackButton extends StatelessWidget {
  const NavBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: BackButton(onPressed: () => di<RoutingManager>().pop()),
    );
  }
}
