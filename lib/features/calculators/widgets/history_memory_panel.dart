import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/input/keyboard_handler.dart';
import '../../../core/services/input/paste_parser.dart';
import '../../../core/theme/app_icons.dart';
import '../../../l10n/l10n.dart';
import '../calculator_model.dart';
import 'shared_buttons.dart';

/// 宽屏停靠历史/记忆面板的断点宽度（与微软计算器 Calculator.xaml 一致）
const double kHistoryDockBreakpoint = 560.0;

enum HistoryMemoryTab { history, memory }

/// 历史与记忆面板（可用于右侧停靠栏或窄屏底部弹层）
class HistoryMemoryPanel extends StatefulWidget {
  const HistoryMemoryPanel({
    super.key,
    required this.historyItems,
    required this.memoryItems,
    required this.showHistoryTab,
    required this.onSelectHistory,
    required this.onRemoveHistory,
    required this.onClearHistory,
    required this.onRecallMemory,
    required this.onAddMemory,
    required this.onSubtractMemory,
    required this.onClearMemoryAt,
    required this.onClearAllMemory,
    this.initialTab = HistoryMemoryTab.history,
    this.showTabBar = true,
    this.hasError = false,
    this.allowMemoryMath = true,
  });

  final List<CalculatorHistoryEntry> historyItems;
  final List<String> memoryItems;
  final bool showHistoryTab;
  final ValueChanged<int> onSelectHistory;
  final ValueChanged<int> onRemoveHistory;
  final VoidCallback onClearHistory;
  final ValueChanged<int> onRecallMemory;
  final ValueChanged<int> onAddMemory;
  final ValueChanged<int> onSubtractMemory;
  final ValueChanged<int> onClearMemoryAt;
  final VoidCallback onClearAllMemory;
  final HistoryMemoryTab initialTab;
  final bool showTabBar;
  final bool hasError;
  final bool allowMemoryMath;

  @override
  State<HistoryMemoryPanel> createState() => _HistoryMemoryPanelState();
}

class _HistoryMemoryPanelState extends State<HistoryMemoryPanel> {
  late HistoryMemoryTab _activeTab;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.showHistoryTab
        ? widget.initialTab
        : HistoryMemoryTab.memory;
  }

  @override
  void didUpdateWidget(covariant HistoryMemoryPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.showHistoryTab && _activeTab == HistoryMemoryTab.history) {
      _activeTab = HistoryMemoryTab.memory;
    } else if (oldWidget.initialTab != widget.initialTab && !widget.showTabBar) {
      _activeTab = widget.showHistoryTab
          ? widget.initialTab
          : HistoryMemoryTab.memory;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final effectiveTab = widget.showHistoryTab
        ? _activeTab
        : HistoryMemoryTab.memory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showTabBar)
          SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (widget.showHistoryTab)
                    _DockTabButton(
                      label: l10n.historyTab,
                      selected: effectiveTab == HistoryMemoryTab.history,
                      onTap: () =>
                          setState(() => _activeTab = HistoryMemoryTab.history),
                    ),
                  if (widget.showHistoryTab) const SizedBox(width: 12),
                  _DockTabButton(
                    label: l10n.memoryTab,
                    selected: effectiveTab == HistoryMemoryTab.memory,
                    onTap: () =>
                        setState(() => _activeTab = HistoryMemoryTab.memory),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: effectiveTab == HistoryMemoryTab.history
              ? _HistoryListContent(
                  items: widget.historyItems,
                  onSelect: widget.onSelectHistory,
                  onRemove: widget.onRemoveHistory,
                  onClearAll: widget.onClearHistory,
                )
              : _MemoryListContent(
                  items: widget.memoryItems,
                  hasError: widget.hasError,
                  allowMemoryMath: widget.allowMemoryMath,
                  onRecall: widget.onRecallMemory,
                  onAdd: widget.onAddMemory,
                  onSubtract: widget.onSubtractMemory,
                  onClearAt: widget.onClearMemoryAt,
                  onClearAll: widget.onClearAllMemory,
                ),
        ),
      ],
    );
  }
}

class _DockTabButton extends StatelessWidget {
  const _DockTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                color: selected
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              height: 3,
              width: selected ? 16 : 0,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryListContent extends StatelessWidget {
  const _HistoryListContent({
    required this.items,
    required this.onSelect,
    required this.onRemove,
    required this.onClearAll,
  });

  final List<CalculatorHistoryEntry> items;
  final ValueChanged<int> onSelect;
  final ValueChanged<int> onRemove;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (items.isEmpty) {
      return Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            l10n.noHistoryYet,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _HistoryItemTile(
                entry: item,
                onTap: () => onSelect(item.engineIndex),
                onDelete: () => onRemove(item.engineIndex),
              );
            },
          ),
        ),
        _ClearAllFooter(
          tooltip: l10n.clearAllHistory,
          onPressed: onClearAll,
        ),
      ],
    );
  }
}

class _HistoryItemTile extends StatefulWidget {
  const _HistoryItemTile({
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  final CalculatorHistoryEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  State<_HistoryItemTile> createState() => _HistoryItemTileState();
}

class _HistoryItemTileState extends State<_HistoryItemTile> {
  bool _hovered = false;

  Future<void> _showMenu(BuildContext context, Offset globalPos) async {
    final l10n = context.l10n;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(globalPos.dx, globalPos.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem(value: 'copy', child: Text(l10n.copy)),
        PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
      ],
    );
    if (choice == 'copy') {
      await Clipboard.setData(
        ClipboardData(text: PasteParser.cleanForCopy(widget.entry.result)),
      );
    } else if (choice == 'delete') {
      widget.onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hoverColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.04);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onSecondaryTapDown: (d) => _showMenu(context, d.globalPosition),
        onLongPressStart: (d) => _showMenu(context, d.globalPosition),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: _hovered ? hoverColor : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      widget.entry.expression,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurface.withValues(alpha: 0.62),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.entry.result,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MemoryListContent extends StatelessWidget {
  const _MemoryListContent({
    required this.items,
    required this.hasError,
    required this.allowMemoryMath,
    required this.onRecall,
    required this.onAdd,
    required this.onSubtract,
    required this.onClearAt,
    required this.onClearAll,
  });

  final List<String> items;
  final bool hasError;
  final bool allowMemoryMath;
  final ValueChanged<int> onRecall;
  final ValueChanged<int> onAdd;
  final ValueChanged<int> onSubtract;
  final ValueChanged<int> onClearAt;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (items.isEmpty) {
      return Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            l10n.nothingInMemory,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            itemCount: items.length,
            itemBuilder: (context, index) {
              return _MemoryItemTile(
                value: items[index],
                hasError: hasError,
                allowMemoryMath: allowMemoryMath,
                onTap: () => onRecall(index),
                onClear: () => onClearAt(index),
                onAdd: () => onAdd(index),
                onSubtract: () => onSubtract(index),
              );
            },
          ),
        ),
        _ClearAllFooter(
          tooltip: l10n.clearAllMemory,
          onPressed: hasError ? null : onClearAll,
        ),
      ],
    );
  }
}

class _MemoryItemTile extends StatefulWidget {
  const _MemoryItemTile({
    required this.value,
    required this.hasError,
    required this.allowMemoryMath,
    required this.onTap,
    required this.onClear,
    required this.onAdd,
    required this.onSubtract,
  });

  final String value;
  final bool hasError;
  final bool allowMemoryMath;
  final VoidCallback onTap;
  final VoidCallback onClear;
  final VoidCallback onAdd;
  final VoidCallback onSubtract;

  @override
  State<_MemoryItemTile> createState() => _MemoryItemTileState();
}

class _MemoryItemTileState extends State<_MemoryItemTile> {
  bool _hovered = false;

  Future<void> _showMenu(BuildContext context, Offset globalPos) async {
    final l10n = context.l10n;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(globalPos.dx, globalPos.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem(value: 'copy', child: Text(l10n.copy)),
        if (!widget.hasError)
          const PopupMenuItem(value: 'mc', child: Text('MC')),
        if (!widget.hasError && widget.allowMemoryMath)
          const PopupMenuItem(value: 'm+', child: Text('M+')),
        if (!widget.hasError && widget.allowMemoryMath)
          const PopupMenuItem(value: 'm-', child: Text('M-')),
      ],
    );
    switch (choice) {
      case 'copy':
        await Clipboard.setData(
          ClipboardData(
            text: PasteParser.cleanForCopy(
              widget.value,
              isProgrammer: !widget.allowMemoryMath,
            ),
          ),
        );
      case 'mc':
        widget.onClear();
      case 'm+':
        widget.onAdd();
      case 'm-':
        widget.onSubtract();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hoverColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.04);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onSecondaryTapDown: (d) => _showMenu(context, d.globalPosition),
        onLongPressStart: (d) => _showMenu(context, d.globalPosition),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Material(
            color: _hovered ? hoverColor : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: widget.hasError ? null : widget.onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      widget.value,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: widget.hasError
                            ? colorScheme.onSurface.withValues(alpha: 0.38)
                            : colorScheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 100),
                      opacity: (_hovered && !widget.hasError) ? 1.0 : 0.0,
                      child: IgnorePointer(
                        ignoring: !_hovered || widget.hasError,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _MiniMemoryAction(
                              label: 'MC',
                              onPressed: widget.onClear,
                            ),
                            if (widget.allowMemoryMath) ...[
                              const SizedBox(width: 2),
                              _MiniMemoryAction(
                                label: 'M+',
                                onPressed: widget.onAdd,
                              ),
                              const SizedBox(width: 2),
                              _MiniMemoryAction(
                                label: 'M-',
                                onPressed: widget.onSubtract,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniMemoryAction extends StatelessWidget {
  const _MiniMemoryAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 28,
      child: FilledButton(
        onPressed: onPressed,
        style: CalcButtonStyles.of(
          context,
          variant: CalcButtonVariant.number,
        ),
        child: Text(label, style: const TextStyle(fontSize: 11)),
      ),
    );
  }
}

class _ClearAllFooter extends StatelessWidget {
  const _ClearAllFooter({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 36,
            height: 36,
            child: TextButton(
              onPressed: onPressed,
              style: CalcButtonStyles.subtle(context),
              child: const Icon(CalculatorIcons.trashCan, size: 16),
            ),
          ),
        ),
      ),
    );
  }
}

/// 窄屏模式下的历史/记忆底部覆盖层（模仿微软计算器 Flyout）
///
/// 支持从底部滑入/滑出与背景遮罩淡入/淡出动画；
/// 展开期间自动向 [KeyboardHandler] 注册覆盖层守卫，拦截底层计算器快捷键并支持按 `Esc` 关闭。
class NarrowHistoryMemoryOverlay extends StatefulWidget {
  const NarrowHistoryMemoryOverlay({
    super.key,
    required this.activeTab,
    required this.onDismiss,
    required this.historyItems,
    required this.memoryItems,
    required this.onSelectHistory,
    required this.onRemoveHistory,
    required this.onClearHistory,
    required this.onRecallMemory,
    required this.onAddMemory,
    required this.onSubtractMemory,
    required this.onClearMemoryAt,
    required this.onClearAllMemory,
    required this.animation,
    this.isActive = true,
    this.hasError = false,
    this.allowMemoryMath = true,
  });

  final HistoryMemoryTab activeTab;
  final VoidCallback onDismiss;
  final List<CalculatorHistoryEntry> historyItems;
  final List<String> memoryItems;
  final ValueChanged<int> onSelectHistory;
  final ValueChanged<int> onRemoveHistory;
  final VoidCallback onClearHistory;
  final ValueChanged<int> onRecallMemory;
  final ValueChanged<int> onAddMemory;
  final ValueChanged<int> onSubtractMemory;
  final ValueChanged<int> onClearMemoryAt;
  final VoidCallback onClearAllMemory;
  final Animation<double> animation;
  final bool isActive;
  final bool hasError;
  final bool allowMemoryMath;

  @override
  State<NarrowHistoryMemoryOverlay> createState() =>
      _NarrowHistoryMemoryOverlayState();
}

class _NarrowHistoryMemoryOverlayState
    extends State<NarrowHistoryMemoryOverlay> {
  bool _guardAttached = false;

  void _handleDismiss() => widget.onDismiss();

  void _syncGuard() {
    if (widget.isActive && !_guardAttached) {
      KeyboardHandler.attachOverlayDismiss(_handleDismiss);
      _guardAttached = true;
    } else if (!widget.isActive && _guardAttached) {
      KeyboardHandler.detachOverlayDismiss(_handleDismiss);
      _guardAttached = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _syncGuard();
  }

  @override
  void didUpdateWidget(covariant NarrowHistoryMemoryOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncGuard();
  }

  @override
  void dispose() {
    if (_guardAttached) {
      KeyboardHandler.detachOverlayDismiss(_handleDismiss);
      _guardAttached = false;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF9F9F9);
    final scrimColor = Colors.black.withValues(alpha: isDark ? 0.42 : 0.30);

    final scrimOpacity = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );
    final sheetSlide =
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: widget.animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        );
    final sheetOpacity = CurvedAnimation(
      parent: widget.animation,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      reverseCurve: const Interval(0.35, 1.0, curve: Curves.easeIn),
    );

    return IgnorePointer(
      ignoring: !widget.isActive,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sheetHeight = (constraints.maxHeight * 0.66).clamp(
            220.0,
            520.0,
          );
          return Stack(
            children: [
              Positioned.fill(
                child: FadeTransition(
                  opacity: scrimOpacity,
                  child: GestureDetector(
                    onTap: widget.onDismiss,
                    child: Container(color: scrimColor),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: sheetHeight,
                child: SlideTransition(
                  position: sheetSlide,
                  child: FadeTransition(
                    opacity: sheetOpacity,
                    child: Material(
                      color: sheetBg,
                      elevation: 16,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: HistoryMemoryPanel(
                          historyItems: widget.historyItems,
                          memoryItems: widget.memoryItems,
                          showHistoryTab:
                              widget.activeTab == HistoryMemoryTab.history,
                          showTabBar: false,
                          initialTab: widget.activeTab,
                          hasError: widget.hasError,
                          allowMemoryMath: widget.allowMemoryMath,
                          onSelectHistory: (idx) {
                            widget.onSelectHistory(idx);
                            widget.onDismiss();
                          },
                          onRemoveHistory: widget.onRemoveHistory,
                          onClearHistory: widget.onClearHistory,
                          onRecallMemory: (idx) {
                            widget.onRecallMemory(idx);
                            widget.onDismiss();
                          },
                          onAddMemory: widget.onAddMemory,
                          onSubtractMemory: widget.onSubtractMemory,
                          onClearMemoryAt: widget.onClearMemoryAt,
                          onClearAllMemory: widget.onClearAllMemory,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 计算器主布局包装器：宽屏右侧停靠 History/Memory 面板（带滑入/滑出动画），
/// 窄屏支持底部弹层（带弹出/收起动画）
class CalculatorBodyWithDock extends StatefulWidget {
  const CalculatorBodyWithDock({
    super.key,
    required this.mainContent,
    required this.model,
    required this.showHistoryTab,
    required this.isDocked,
    this.hasError = false,
    this.allowMemoryMath = true,
    this.narrowOverlayTab,
    this.onDismissOverlay,
  });

  final Widget mainContent;
  final CalculatorModel model;
  final bool showHistoryTab;
  final bool isDocked;
  final bool hasError;
  final bool allowMemoryMath;
  final HistoryMemoryTab? narrowOverlayTab;
  final VoidCallback? onDismissOverlay;

  @override
  State<CalculatorBodyWithDock> createState() => _CalculatorBodyWithDockState();
}

class _CalculatorBodyWithDockState extends State<CalculatorBodyWithDock>
    with TickerProviderStateMixin {
  late final AnimationController _dockController;
  late final CurvedAnimation _dockAnimation;

  late final AnimationController _overlayController;
  HistoryMemoryTab? _renderedOverlayTab;

  bool get _shouldShowOverlay =>
      !widget.isDocked &&
      widget.narrowOverlayTab != null &&
      widget.onDismissOverlay != null;

  @override
  void initState() {
    super.initState();
    _dockController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      reverseDuration: const Duration(milliseconds: 200),
      value: widget.isDocked ? 1.0 : 0.0,
    );
    _dockAnimation = CurvedAnimation(
      parent: _dockController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    _overlayController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      reverseDuration: const Duration(milliseconds: 200),
    )..addStatusListener(_onOverlayStatusChanged);

    if (_shouldShowOverlay) {
      _renderedOverlayTab = widget.narrowOverlayTab;
      _overlayController.forward();
    }
  }

  void _onOverlayStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.dismissed &&
        !_shouldShowOverlay &&
        _renderedOverlayTab != null &&
        mounted) {
      setState(() => _renderedOverlayTab = null);
    }
  }

  @override
  void didUpdateWidget(covariant CalculatorBodyWithDock oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 窗口宽窄变化时平滑展开/收起右侧停靠面板
    if (widget.isDocked != oldWidget.isDocked) {
      if (widget.isDocked) {
        _dockController.forward();
      } else {
        _dockController.reverse();
      }
    }

    // 窄屏底部弹层弹出/收起动画
    if (_shouldShowOverlay) {
      _renderedOverlayTab = widget.narrowOverlayTab;
      _overlayController.forward();
    } else if (_renderedOverlayTab != null) {
      _overlayController.reverse();
    }
  }

  @override
  void dispose() {
    _overlayController.removeStatusListener(_onOverlayStatusChanged);
    _overlayController.dispose();
    _dockAnimation.dispose();
    _dockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final dockWidth = screenWidth >= 1024
        ? 320.0
        : (screenWidth * 0.40).clamp(240.0, 320.0);

    return Stack(
      children: [
        Row(
          children: [
            Expanded(child: widget.mainContent),
            AnimatedBuilder(
              animation: _dockAnimation,
              builder: (context, child) {
                final factor = _dockAnimation.value;
                if (factor <= 0.001) {
                  return const SizedBox.shrink();
                }
                return ClipRect(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: factor,
                    child: Opacity(
                      opacity: factor.clamp(0.0, 1.0),
                      child: SizedBox(width: dockWidth, child: child),
                    ),
                  ),
                );
              },
              child: HistoryMemoryPanel(
                historyItems: widget.model.historyItems,
                memoryItems: widget.model.memoryItems,
                showHistoryTab: widget.showHistoryTab,
                hasError: widget.hasError,
                allowMemoryMath: widget.allowMemoryMath,
                onSelectHistory: widget.model.loadHistoryAt,
                onRemoveHistory: widget.model.removeHistoryAt,
                onClearHistory: widget.model.clearHistory,
                onRecallMemory: widget.model.memoryRecallAt,
                onAddMemory: widget.model.memoryAddAt,
                onSubtractMemory: widget.model.memorySubtractAt,
                onClearMemoryAt: widget.model.memoryClearAt,
                onClearAllMemory: widget.model.memoryClear,
              ),
            ),
          ],
        ),
        if (_renderedOverlayTab != null && widget.onDismissOverlay != null)
          Positioned.fill(
            child: NarrowHistoryMemoryOverlay(
              activeTab: _renderedOverlayTab!,
              onDismiss: widget.onDismissOverlay!,
              animation: _overlayController,
              isActive: _shouldShowOverlay,
              historyItems: widget.model.historyItems,
              memoryItems: widget.model.memoryItems,
              hasError: widget.hasError,
              allowMemoryMath: widget.allowMemoryMath,
              onSelectHistory: widget.model.loadHistoryAt,
              onRemoveHistory: widget.model.removeHistoryAt,
              onClearHistory: widget.model.clearHistory,
              onRecallMemory: widget.model.memoryRecallAt,
              onAddMemory: widget.model.memoryAddAt,
              onSubtractMemory: widget.model.memorySubtractAt,
              onClearMemoryAt: widget.model.memoryClearAt,
              onClearAllMemory: widget.model.memoryClear,
            ),
          ),
      ],
    );
  }
}
