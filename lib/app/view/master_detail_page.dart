import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_it/flutter_it.dart';

import '../../common/page_ids.dart';
import '../../common/view/global_keys.dart';
import '../../extensions/build_context_x.dart';
import 'create_master_items.dart';
import 'master_panel.dart';
import 'routing_manager.dart';

class MasterDetailPage extends StatelessWidget with WatchItMixin {
  const MasterDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final routingManager = di<RoutingManager>();
    final canPopRoute = watchPropertyValue((RoutingManager m) => m.canPop);

    final drawer = Drawer(
      width: 256,
      elevation: 16,
      child: const MasterPanel(isInDrawer: true),
    );

    return PopScope(
      canPop: !canPopRoute,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final scaffoldState = masterScaffoldKey.currentState;
        if (scaffoldState?.isDrawerOpen ?? false) {
          scaffoldState!.closeDrawer();
          return;
        }
        if (routingManager.canPop) {
          routingManager.pop();
        }
      },
      child: Scaffold(
        key: masterScaffoldKey,
        drawer: drawer,
        drawerScrimColor: Colors.black.withValues(alpha: 0.25),
        body: Row(
          children: [
            if (context.showMasterPanel) const MasterPanel(),
            if (context.showMasterPanel) const VerticalDivider(),
            Expanded(
              child: Navigator(
                initialRoute: routingManager.selectedPageId ?? PageIDs.standard,
                onDidRemovePage: (page) {},
                key: routingManager.masterNavigatorKey,
                observers: [routingManager],
                onGenerateRoute: (settings) {
                  final masterItems = getAllMasterItems();
                  final page =
                      (masterItems.firstWhereOrNull(
                                (e) => e.pageId == settings.name && !e.isTitle,
                              ) ??
                              masterItems.firstWhere(
                                (e) => e.pageId == PageIDs.standard,
                              ))
                          .pageBuilder(context);

                  return PageRouteBuilder(
                    settings: settings,
                    maintainState: PageIDs.permanent.contains(settings.name),
                    pageBuilder: (context, _, _) => page,
                    transitionDuration: const Duration(milliseconds: 120),
                    reverseTransitionDuration: const Duration(
                      milliseconds: 100,
                    ),
                    transitionsBuilder: (context, animation, _, child) =>
                        FadeTransition(opacity: animation, child: child),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}