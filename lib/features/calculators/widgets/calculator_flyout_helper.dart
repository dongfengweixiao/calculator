import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import 'shared_buttons.dart';

/// 以与弹窗相同的顶层窗口坐标系定位并展示微软计算器风格的 Flyout 弹出面板
Future<void> showCalculatorFlyout({
  required BuildContext context,
  required GlobalKey anchorKey,
  required double contentWidth,
  double estimatedHeight = 140.0,
  required Widget Function(BuildContext dialogContext) contentBuilder,
}) async {
  final renderBox = anchorKey.currentContext?.findRenderObject() as RenderBox?;
  final rootOverlay = Navigator.of(
    context,
    rootNavigator: true,
  ).overlay?.context.findRenderObject() as RenderBox?;
  if (renderBox == null || rootOverlay == null) return;

  final topLeft = renderBox.localToGlobal(Offset.zero, ancestor: rootOverlay);
  final anchor = topLeft & renderBox.size;
  final overlaySize = rootOverlay.size;

  const padding = 4.0;
  final totalWidth = contentWidth + padding * 2;
  final maxLeft = (overlaySize.width - totalWidth - 4.0).clamp(
    4.0,
    double.infinity,
  );
  final left = anchor.left.clamp(4.0, maxLeft);
  final preferredTop = anchor.bottom + 4.0;
  final maxTop = (overlaySize.height - estimatedHeight - 8.0).clamp(
    4.0,
    double.infinity,
  );
  final top = preferredTop <= maxTop
      ? preferredTop
      : (anchor.top - estimatedHeight - 4.0).clamp(4.0, maxTop);
  final maxContentHeight = (overlaySize.height - top - 8.0).clamp(
    60.0,
    double.infinity,
  );

  final isDark = Theme.of(context).brightness == Brightness.dark;
  final flyoutBg = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF9F9F9);
  final borderColor = isDark
      ? Colors.white.withValues(alpha: 0.10)
      : Colors.black.withValues(alpha: 0.08);

  await showGeneralDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (dialogContext, _, _) => Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => Navigator.of(dialogContext).pop(),
          ),
        ),
        Positioned(
          left: left,
          top: top,
          child: Material(
            color: flyoutBg,
            elevation: 8,
            shadowColor: Colors.black.withValues(alpha: isDark ? 0.55 : 0.22),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: borderColor),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxContentHeight),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(padding),
                child: contentBuilder(dialogContext),
              ),
            ),
          ),
        ),
      ],
    ),
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.02),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// 统一的 Flyout 触发按钮（弹出期间保持选中背景高亮，与原版微软计算器一致）
class CalcFlyoutTriggerButton extends StatelessWidget {
  const CalcFlyoutTriggerButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isOpen = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.055);
    final baseStyle = CalcButtonStyles.subtle(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: SizedBox(
        height: double.infinity,
        child: TextButton(
          onPressed: onPressed,
          style: baseStyle.copyWith(
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 10),
            ),
            backgroundColor: isOpen
                ? WidgetStatePropertyAll(activeBg)
                : baseStyle.backgroundColor,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 4),
              const Icon(CalculatorIcons.downArrow, size: 10),
            ],
          ),
        ),
      ),
    );
  }
}
