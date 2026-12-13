import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wincalc_engine/wincalc_engine.dart';

import '../../../core/theme/app_icons.dart';
import '../../../l10n/l10n.dart';

/// 计算结果显示组件（模仿微软计算器 CalculationResult）
///
/// 右对齐、SemiBold、按可用宽度在 [minFontSize] ~ maxFontSize 间自适应字号；
/// 当达到最小字号仍溢出时自动启用水平滚动与左右箭头按钮，并支持右键与长按复制/粘贴。
class CalculationResult extends StatefulWidget {
  final VoidCallback? onLeftButton;
  final VoidCallback? onRightButton;
  final VoidCallback? onCopy;
  final VoidCallback? onPaste;
  final bool compact;
  final bool hasError;

  /// 结果文本内容
  final String result;

  const CalculationResult({
    super.key,
    this.onLeftButton,
    this.onRightButton,
    this.onCopy,
    this.onPaste,
    this.compact = false,
    this.hasError = false,
    this.result = '0',
  });

  static const double minFontSize = 14.0;

  @override
  State<CalculationResult> createState() => _CalculationResultState();
}

class _CalculationResultState extends State<CalculationResult> {
  final ScrollController _scrollController = ScrollController();
  bool _canScrollLeft = false;
  bool _canScrollRight = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollIndicators);
  }

  @override
  void didUpdateWidget(covariant CalculationResult oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result != widget.result) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        _scrollController.jumpTo(0);
        _updateScrollIndicators();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _updateScrollIndicators() {
    if (!mounted || !_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final canLeft = pos.pixels < pos.maxScrollExtent - 1;
    final canRight = pos.pixels > pos.minScrollExtent + 1;
    if (canLeft != _canScrollLeft || canRight != _canScrollRight) {
      setState(() {
        _canScrollLeft = canLeft;
        _canScrollRight = canRight;
      });
    }
  }

  void _scrollBy(double delta) {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final target = (pos.pixels + delta).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
    );
  }

  Future<void> _showContextMenu(BuildContext context, Offset globalPos) async {
    if (widget.onCopy == null && widget.onPaste == null) return;
    final l10n = context.l10n;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final hasClipboardText =
        widget.onPaste != null && await Clipboard.hasStrings();
    if (!context.mounted) return;
    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(globalPos.dx, globalPos.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      items: [
        if (widget.onCopy != null)
          PopupMenuItem<String>(value: 'copy', child: Text(l10n.copy)),
        if (widget.onPaste != null)
          PopupMenuItem<String>(
            value: 'paste',
            enabled: hasClipboardText,
            child: Text(l10n.paste),
          ),
      ],
    );
    if (selected == 'copy') {
      widget.onCopy?.call();
    } else if (selected == 'paste') {
      widget.onPaste?.call();
    }
  }

  double _measureWidth(
    String text,
    double fontSize,
    TextDirection textDirection,
    TextScaler textScaler,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          height: 1.12,
          letterSpacing: -0.5,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      maxLines: 1,
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout();
    return painter.width;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final maxFontSize = widget.compact
        ? 34.0
        : (screenHeight >= 800 ? 64.0 : 46.0);
    final displayText = widget.hasError
        ? CalculatorErrorLocalizer.localizeDisplay(
            widget.result,
            Localizations.localeOf(context),
          )
        : widget.result;
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);

    return Semantics(
      liveRegion: true,
      label: displayText,
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent || event is KeyRepeatEvent) {
            if (event.logicalKey == LogicalKeyboardKey.arrowLeft &&
                _canScrollLeft) {
              widget.onLeftButton?.call();
              _scrollBy(120);
              return KeyEventResult.handled;
            }
            if (event.logicalKey == LogicalKeyboardKey.arrowRight &&
                _canScrollRight) {
              widget.onRightButton?.call();
              _scrollBy(-120);
              return KeyEventResult.handled;
            }
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onSecondaryTapDown: (details) =>
              _showContextMenu(context, details.globalPosition),
          onLongPressStart: (details) =>
              _showContextMenu(context, details.globalPosition),
          child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availWidth = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 320.0;
            final availHeight = constraints.maxHeight.isFinite
                ? constraints.maxHeight
                : 80.0;

            final heightCappedMax = (availHeight / 1.18).clamp(
              CalculationResult.minFontSize,
              maxFontSize,
            );

            final widthAtMax = _measureWidth(
              displayText,
              heightCappedMax,
              textDirection,
              textScaler,
            );

            double resolvedFontSize = heightCappedMax;
            bool needsHorizontalScroll = false;

            if (widthAtMax > availWidth && availWidth > 0) {
              final scaled = (heightCappedMax * (availWidth / widthAtMax))
                  .clamp(CalculationResult.minFontSize, heightCappedMax);
              resolvedFontSize = scaled;
              final widthAtResolved = _measureWidth(
                displayText,
                resolvedFontSize,
                textDirection,
                textScaler,
              );
              needsHorizontalScroll = widthAtResolved > availWidth;
            }

            if (!needsHorizontalScroll) {
              return Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Results(value: displayText, fontSize: resolvedFontSize),
                ),
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (_canScrollLeft)
                  _ResultScrollChevron(
                    icon: CalculatorIcons.leftArrow,
                    onPressed: () {
                      widget.onLeftButton?.call();
                      _scrollBy(availWidth * 0.7);
                    },
                  ),
                Expanded(
                  child: NotificationListener<ScrollMetricsNotification>(
                    onNotification: (_) {
                      _updateScrollIndicators();
                      return false;
                    },
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Results(
                          value: displayText,
                          fontSize: CalculationResult.minFontSize,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_canScrollRight)
                  _ResultScrollChevron(
                    icon: CalculatorIcons.rightArrow,
                    onPressed: () {
                      widget.onRightButton?.call();
                      _scrollBy(-availWidth * 0.7);
                    },
                  ),
              ],
            );
          },
        ),
      ),
    ),
    ),
    );
  }
}

class _ResultScrollChevron extends StatelessWidget {
  const _ResultScrollChevron({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        icon: Icon(
          icon,
          size: 13,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

/// 结果文本组件
class Results extends StatelessWidget {
  final String value;
  final double fontSize;

  const Results({super.key, required this.value, this.fontSize = 46});

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      textAlign: TextAlign.right,
      maxLines: 1,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        height: 1.12,
        letterSpacing: -0.5,
        color: Theme.of(context).colorScheme.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
