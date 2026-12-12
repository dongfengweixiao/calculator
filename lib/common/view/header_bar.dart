import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/view/routing_manager.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/target_platform_x.dart';
import '../../l10n/l10n.dart';
import 'global_keys.dart';
import 'nav_back_button.dart';

enum HeaderBarStyle { normal, undecorated, hidden }

/// 页面顶部模式导航栏（位于 32px 独立窗口标题栏下方，高度 48px）
///
/// 负责展示汉堡菜单/返回按钮、当前模式标题（如「标准」「科学」「设置」）、
/// 标题旁按钮（如标准模式的置顶按钮）以及右侧页面动作（如窄屏历史按钮）。
/// 不再包含窗口最小化/最大化/关闭按钮（已独立至顶层 AppTitleBar）。
class HeaderBar extends StatelessWidget
    with WatchItMixin
    implements PreferredSizeWidget {
  const HeaderBar({
    super.key,
    this.title,
    this.titleTrailing,
    this.leadingOverride,
    this.actions,
    this.style = HeaderBarStyle.normal,
    this.titleSpacing = 0,
    this.backgroundColor,
    this.foregroundColor,
    required this.adaptive,
    this.includeBackButton = true,
    this.includeSidebarButton = true,
    this.compact = false,
  });

  final Widget? title;
  final Widget? titleTrailing;
  final Widget? leadingOverride;
  final List<Widget>? actions;
  final HeaderBarStyle style;
  final double? titleSpacing;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final bool adaptive;
  final bool includeBackButton;
  final bool includeSidebarButton;
  final bool compact;

  static const double _pageHeaderHeight = 48.0;

  @override
  Widget build(BuildContext context) {
    final useSidebarButton = includeSidebarButton;
    final useBackButton = isMobile ? true : includeBackButton;

    Widget? leading;

    final canPop = useBackButton
        ? watchPropertyValue((RoutingManager m) => m.canPop)
        : false;

    final scaffoldState = masterScaffoldKey.currentState;
    final isDrawerOpen = isMacOS
        ? (scaffoldState?.isEndDrawerOpen ?? false)
        : (scaffoldState?.isDrawerOpen ?? false);

    if (leadingOverride != null) {
      leading = leadingOverride;
    } else if (useBackButton && canPop) {
      leading = const NavBackButton();
    } else if (useSidebarButton && !context.showMasterPanel && !isDrawerOpen) {
      leading = const SidebarButton();
    } else {
      leading = null;
    }

    if (isMobile) {
      return AppBar(
        backgroundColor: backgroundColor,
        titleSpacing: titleSpacing,
        centerTitle: false,
        leading: leading,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) Flexible(child: title!),
            if (titleTrailing != null) ...[
              const SizedBox(width: 6),
              titleTrailing!,
            ],
          ],
        ),
        actions: actions,
        foregroundColor: foregroundColor,
        automaticallyImplyLeading: includeBackButton,
      );
    }

    if (style == HeaderBarStyle.hidden) {
      return const SizedBox.shrink();
    }

    final bgColor = backgroundColor ?? context.theme.scaffoldBackgroundColor;
    final fgColor = foregroundColor ?? context.colorScheme.onSurface;
    final barHeight = compact ? 36.0 : _pageHeaderHeight;

    return Material(
      color: bgColor,
      child: SizedBox(
        height: barHeight,
        child: Row(
          children: [
            if (leading != null)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: leading,
              ),
            Expanded(
              child: Container(
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.only(
                  left: (titleSpacing ?? 0) + 6,
                  right: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null)
                      Flexible(
                        child: DefaultTextStyle(
                          style: TextStyle(
                            color: fgColor,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                          child: title!,
                        ),
                      ),
                    if (titleTrailing != null) ...[
                      const SizedBox(width: 8),
                      titleTrailing!,
                    ],
                  ],
                ),
              ),
            ),
            ...?actions,
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size(
    0,
    style == HeaderBarStyle.hidden
        ? 0
        : (isMobile ? kToolbarHeight : (compact ? 36.0 : _pageHeaderHeight)),
  );
}

class SidebarButton extends StatelessWidget {
  const SidebarButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IconButton(
        tooltip: context.l10n.openNavigation,
        style: IconButton.styleFrom(
          fixedSize: const Size(40, 36),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        onPressed: () {
          if (isMacOS) {
            masterScaffoldKey.currentState?.openEndDrawer();
          } else {
            masterScaffoldKey.currentState?.openDrawer();
          }
        },
        icon: const Icon(Icons.menu_rounded, size: 18),
      ),
    );
  }
}
