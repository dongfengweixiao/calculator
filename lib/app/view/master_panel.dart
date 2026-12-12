import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/view/global_keys.dart';
import '../../extensions/target_platform_x.dart';
import '../../l10n/l10n.dart';
import 'create_master_items.dart';
import 'master_tile.dart';
import 'routing_manager.dart';

class MasterPanel extends StatelessWidget {
  const MasterPanel({super.key, this.isInDrawer = false});

  final bool isInDrawer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      width: 256,
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  const SizedBox(width: 4),
                  if (isInDrawer)
                    IconButton(
                      tooltip: l10n.openNavigation,
                      icon: const Icon(Icons.menu_rounded, size: 18),
                      style: IconButton.styleFrom(
                        fixedSize: const Size(40, 36),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      onPressed: () {
                        if (isMacOS) {
                          masterScaffoldKey.currentState?.closeEndDrawer();
                        } else {
                          masterScaffoldKey.currentState?.closeDrawer();
                        }
                      },
                    ),
                ],
              ),
            ),
            const Expanded(child: MasterList()),
          ],
        ),
      ),
    );
  }
}

class MasterList extends StatelessWidget with WatchItMixin {
  const MasterList({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedPageId = watchPropertyValue(
      (RoutingManager m) => m.selectedPageId,
    );

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverList.builder(
                itemCount: permanentMasterItems.length,
                itemBuilder: (context, index) => MasterTileWithPageId(
                  item: permanentMasterItems.elementAt(index),
                  selectedPageId: selectedPageId,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
            ],
          ),
        ),
        if (settingsMasterItem != null) ...[
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: MasterTileWithPageId(
              item: settingsMasterItem!,
              selectedPageId: selectedPageId,
            ),
          ),
        ],
      ],
    );
  }
}
