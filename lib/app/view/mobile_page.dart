import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_it/flutter_it.dart';

import '../../common/view/global_keys.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import '../app_model.dart';
import 'create_master_items.dart';
import 'master_panel.dart';
import 'mobile_bottom_bar.dart';
import 'routing_manager.dart';

class MobilePage extends StatelessWidget with WatchItMixin {
  const MobilePage({super.key, required this.page});

  final Widget page;

  @override
  Widget build(BuildContext context) {
    final fullWindowMode =
        watchPropertyValue((AppModel m) => m.fullWindowMode) ?? false;

    return PopScope(
      canPop: !fullWindowMode,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (fullWindowMode) {
          di<AppModel>().setFullWindowMode(false);
        }
      },
      child: Scaffold(
        key: masterScaffoldKey,
        drawer: const Drawer(
          width: 256,
          elevation: 16,
          child: MasterPanel(isInDrawer: true),
        ),
        resizeToAvoidBottomInset: false,
        extendBody: true,
        extendBodyBehindAppBar: true,
        bottomNavigationBar: (!context.showMasterPanel && !fullWindowMode)
            ? const Hero(tag: 'bottomPlayer', child: MobileBottomBar())
            : null,
        body: Row(
          children: [
            if (context.showMasterPanel && !fullWindowMode) ...[
              const Hero(tag: 'masterPanel', child: MasterRail()),
              const Hero(
                tag: 'masterPanelDivider',
                child: Material(child: VerticalDivider()),
              ),
            ],
            Expanded(child: page),
          ],
        ),
      ),
    );
  }
}

class MasterRail extends StatelessWidget with WatchItMixin {
  const MasterRail({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedPageId = watchPropertyValue(
      (RoutingManager m) => m.selectedPageId,
    );

    final selectableItems = permanentMasterItems
        .where((e) => !e.isTitle)
        .toList();

    final destinations = selectableItems
        .map(
          (e) => NavigationRailDestination(
            icon: e.iconBuilder(false),
            label: e.titleBuilder(context),
            selectedIcon: e.iconBuilder(true),
            padding: const EdgeInsets.symmetric(vertical: kSmallestSpace),
          ),
        )
        .toList();

    final selectedItem = selectableItems.firstWhereOrNull(
      (e) => e.pageId == selectedPageId,
    );

    return SizedBox(
      width: 200,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: NavigationRail(
                  onDestinationSelected: (index) {
                    final item = selectableItems.elementAt(index);
                    di<RoutingManager>().push(pageId: item.pageId);
                  },
                  extended: true,
                  destinations: destinations,
                  selectedIndex: selectedItem == null
                      ? 0
                      : selectableItems.indexOf(selectedItem),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
