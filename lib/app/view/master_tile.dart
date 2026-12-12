import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/view/global_keys.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import 'master_item.dart';
import 'routing_manager.dart';

class MasterTileWithPageId extends StatelessWidget {
  const MasterTileWithPageId({
    super.key,
    required this.item,
    required this.selectedPageId,
  });

  final MasterItem item;
  final String? selectedPageId;

  @override
  Widget build(BuildContext context) {
    if (item.isTitle) {
      return Padding(
        padding: const EdgeInsets.only(left: 16, top: 16, bottom: 8),
        child: item.titleBuilder(context),
      );
    }
    return MasterTile(
      key: ValueKey(item.pageId),
      onTap: () => di<RoutingManager>().push(pageId: item.pageId),
      pageId: item.pageId,
      leading: item.iconBuilder(selectedPageId == item.pageId),
      title: item.titleBuilder(context),
      subtitle: item.subtitleBuilder?.call(context),
      selected: selectedPageId == item.pageId,
    );
  }
}

class MasterTile extends StatelessWidget {
  const MasterTile({
    super.key,
    this.selected,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.pageId,
    required this.onTap,
  });

  final bool? selected;
  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final Widget? trailing;
  final String pageId;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    final isSelected = selected ?? false;
    final colorScheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: kMediumSpace,
        vertical: 2,
      ),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kButtonRadius),
        ),
        selected: isSelected,
        selectedTileColor: colorScheme.secondaryContainer.withValues(
          alpha: 0.6,
        ),
        selectedColor: colorScheme.onSecondaryContainer,
        leading: leading,
        title: title,
        subtitle: subtitle,
        trailing: trailing,
        onTap: () {
          masterScaffoldKey.currentState
            ?..closeEndDrawer()
            ..closeDrawer();
          onTap();
        },
      ),
    );
  }
}
