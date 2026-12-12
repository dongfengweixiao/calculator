import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';

/// 表达式显示组件（模仿微软计算器 OverflowTextBlock）
///
/// 右对齐展示当前计算表达式；仅在内容水平溢出时显示左右滚动箭头按钮。
class CalculationExpression extends StatefulWidget {
  final VoidCallback? onLeftButton;
  final VoidCallback? onRightButton;

  /// 表达式文本内容
  final String expression;

  const CalculationExpression({
    super.key,
    this.onLeftButton,
    this.onRightButton,
    this.expression = '',
  });

  @override
  State<CalculationExpression> createState() => _CalculationExpressionState();
}

class _CalculationExpressionState extends State<CalculationExpression> {
  final ScrollController _scrollController = ScrollController();
  bool _canScrollLeft = false;
  bool _canScrollRight = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollIndicators);
  }

  @override
  void didUpdateWidget(covariant CalculationExpression oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expression != widget.expression) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        // reverse: true means offset 0 is the rightmost end (latest tokens)
        _scrollController.jumpTo(0);
        _updateScrollIndicators();
      });
    }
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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final exprColor = colorScheme.onSurface.withValues(alpha: 0.62);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_canScrollLeft)
            _ScrollChevronButton(
              icon: CalculatorIcons.leftArrow,
              onPressed: () {
                widget.onLeftButton?.call();
                _scrollBy(80);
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
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      widget.expression,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 14,
                        color: exprColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_canScrollRight)
            _ScrollChevronButton(
              icon: CalculatorIcons.rightArrow,
              onPressed: () {
                widget.onRightButton?.call();
                _scrollBy(-80);
              },
            ),
        ],
      ),
    );
  }
}

class _ScrollChevronButton extends StatelessWidget {
  const _ScrollChevronButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        icon: Icon(
          icon,
          size: 12,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

/// 表达式文本组件
class ExpressionText extends StatelessWidget {
  final String value;

  const ExpressionText({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      textAlign: TextAlign.right,
      overflow: TextOverflow.visible,
      maxLines: 1,
      style: TextStyle(
        fontSize: 14,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.62),
      ),
    );
  }
}
