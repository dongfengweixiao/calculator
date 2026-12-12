import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../../app/app_model.dart';
import '../../app/view/routing_manager.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/target_platform_x.dart';
import 'global_keys.dart';
import 'icons.dart';
import 'nav_back_button.dart';
import 'ui_constants.dart';

enum HeaderBarStyle { normal, undecorated, hidden }

class HeaderBar extends StatelessWidget
    with WatchItMixin
    implements PreferredSizeWidget {
  const HeaderBar({
    super.key,
    this.title,
    this.actions,
    this.style = HeaderBarStyle.normal,
    this.titleSpacing = 0,
    this.backgroundColor,
    this.foregroundColor,
    required this.adaptive,
    this.includeBackButton = true,
    this.includeSidebarButton = true,
  });

  final Widget? title;
  final List<Widget>? actions;
  final HeaderBarStyle style;
  final double? titleSpacing;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final bool adaptive;
  final bool includeBackButton;
  final bool includeSidebarButton;

  @override
  Widget build(BuildContext context) {
    final useSidebarButton = isMobile ? false : includeSidebarButton;
    final useBackButton = isMobile ? true : includeBackButton;

    Widget? leading;

    final canPop = useBackButton
        ? watchPropertyValue((RoutingManager m) => m.canPop)
        : false;

    if (useSidebarButton &&
        !context.showMasterPanel &&
        masterScaffoldKey.currentState?.isDrawerOpen == false) {
      leading = const SidebarButton();
    } else {
      if (useBackButton && canPop) {
        leading = const NavBackButton();
      } else {
        leading = isMobile ? const SizedBox(width: 60) : null;
      }
    }

    if (isMobile) {
      return AppBar(
        backgroundColor: backgroundColor,
        titleSpacing: titleSpacing,
        centerTitle: true,
        title: title ?? const Text(''),
        actions: actions,
        foregroundColor: foregroundColor,
        automaticallyImplyLeading: includeBackButton,
      );
    }

    var theStyle = style;
    if (adaptive) {
      theStyle = watchPropertyValue((AppModel m) => m.showWindowControls)
          ? HeaderBarStyle.normal
          : HeaderBarStyle.undecorated;
    }

    if (theStyle == HeaderBarStyle.hidden) {
      return const SizedBox.shrink();
    }

    final bgColor = backgroundColor ?? context.theme.scaffoldBackgroundColor;
    final fgColor = foregroundColor ?? context.colorScheme.onSurface;
    final showControls =
        theStyle == HeaderBarStyle.normal && (isWindows || isLinux);

    return Material(
      color: bgColor,
      child: SizedBox(
        height: kTitleBarHeight,
        child: Row(
          children: [
            if (isMacOS && !context.showMasterPanel) const SizedBox(width: 72),
            if (leading != null && !(!context.showMasterPanel && isMacOS))
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: leading,
              ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onDoubleTap: () async {
                  if (await windowManager.isMaximized()) {
                    await windowManager.unmaximize();
                  } else {
                    await windowManager.maximize();
                  }
                },
                child: DragToMoveArea(
                  child: Container(
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.symmetric(
                      horizontal: titleSpacing ?? 12,
                    ).add(const EdgeInsets.only(left: 12)),
                    child: DefaultTextStyle(
                      style:
                          context.textTheme.titleMedium?.copyWith(
                            color: fgColor,
                            fontWeight: FontWeight.w500,
                          ) ??
                          TextStyle(color: fgColor, fontSize: 16),
                      overflow: TextOverflow.ellipsis,
                      child: title ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
            if ((!context.showMasterPanel && isMacOS) && leading != null)
              Padding(padding: const EdgeInsets.only(left: 10), child: leading),
            ...?actions,
            if (showControls) _DesktopWindowControls(foregroundColor: fgColor),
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
        : (isMobile ? kToolbarHeight : kTitleBarHeight),
  );
}

class _DesktopWindowControls extends StatefulWidget {
  const _DesktopWindowControls({required this.foregroundColor});

  final Color foregroundColor;

  @override
  State<_DesktopWindowControls> createState() => _DesktopWindowControlsState();
}

class _DesktopWindowControlsState extends State<_DesktopWindowControls>
    with WindowListener {
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _syncMaximized();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  Future<void> _syncMaximized() async {
    final maximized = await windowManager.isMaximized();
    if (mounted) {
      setState(() => _isMaximized = maximized);
    }
  }

  @override
  void onWindowMaximize() {
    if (mounted) setState(() => _isMaximized = true);
  }

  @override
  void onWindowUnmaximize() {
    if (mounted) setState(() => _isMaximized = false);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _WindowControlButton(
          icon: Icons.minimize_rounded,
          foregroundColor: widget.foregroundColor,
          onPressed: () => windowManager.minimize(),
        ),
        _WindowControlButton(
          icon: _isMaximized
              ? Icons.filter_none_rounded
              : Icons.crop_square_rounded,
          iconSize: _isMaximized ? 14 : 16,
          foregroundColor: widget.foregroundColor,
          onPressed: () async {
            if (_isMaximized) {
              await windowManager.unmaximize();
            } else {
              await windowManager.maximize();
            }
          },
        ),
        _WindowControlButton(
          icon: Icons.close_rounded,
          foregroundColor: widget.foregroundColor,
          isClose: true,
          onPressed: () => windowManager.close(),
        ),
      ],
    );
  }
}

class _WindowControlButton extends StatefulWidget {
  const _WindowControlButton({
    required this.icon,
    required this.foregroundColor,
    required this.onPressed,
    this.isClose = false,
    this.iconSize = 16,
  });

  final IconData icon;
  final Color foregroundColor;
  final VoidCallback onPressed;
  final bool isClose;
  final double iconSize;

  @override
  State<_WindowControlButton> createState() => _WindowControlButtonState();
}

class _WindowControlButtonState extends State<_WindowControlButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hoverBg = widget.isClose
        ? const Color(0xFFE81123)
        : widget.foregroundColor.withValues(alpha: 0.08);
    final iconColor = widget.isClose && _hovered
        ? Colors.white
        : widget.foregroundColor;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: Container(
          width: 46,
          height: kTitleBarHeight,
          color: _hovered ? hoverBg : Colors.transparent,
          alignment: Alignment.center,
          child: Icon(widget.icon, size: widget.iconSize, color: iconColor),
        ),
      ),
    );
  }
}

class SidebarButton extends StatelessWidget {
  const SidebarButton({super.key});

  @override
  Widget build(BuildContext context) {
    final iconSize = context.theme.iconTheme.size ?? 24.0;
    return Center(
      child: IconButton(
        onPressed: () {
          if (isMacOS) {
            masterScaffoldKey.currentState?.openEndDrawer();
          } else {
            masterScaffoldKey.currentState?.openDrawer();
          }
        },
        icon: Iconz.sidebar == Iconz.materialSidebar
            ? Transform.flip(flipX: true, child: Icon(Iconz.materialSidebar))
            : Icon(Iconz.sidebar, size: iconSize),
      ),
    );
  }
}
