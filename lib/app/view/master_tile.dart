import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/view/global_keys.dart';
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
        padding: const EdgeInsets.only(left: 16, top: 14, bottom: 6, right: 16),
        child: DefaultTextStyle(
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: context.colorScheme.onSurfaceVariant,
          ),
          child: item.titleBuilder(context),
        ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedBg = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.045);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
      child: Material(
        color: isSelected ? selectedBg : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: () {
            masterScaffoldKey.currentState
              ?..closeEndDrawer()
              ..closeDrawer();
            onTap();
          },
          child: SizedBox(
            height: 38,
            child: Row(
              children: [
                // Windows 11 NavigationView left accent indicator pill
                Container(
                  width: 3,
                  height: 16,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colorScheme.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
                const SizedBox(width: 11),
                if (leading != null)
                  IconTheme(
                    data: IconThemeData(
                      size: 16,
                      color: colorScheme.onSurface,
                    ),
                    child: SizedBox(
                      width: 20,
                      child: Center(child: leading),
                    ),
                  ),
                const SizedBox(width: 14),
                Expanded(
                  child: DefaultTextStyle(
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      color: colorScheme.onSurface,
                    ),
                    overflow: TextOverflow.ellipsis,
                    child: title ?? const SizedBox.shrink(),
                  ),
                ),
                if (trailing != null) ...[
                  trailing!,
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
