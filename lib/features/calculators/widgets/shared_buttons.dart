import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';

/// 共享按钮组件
///
/// 包含在多个计算器页面中重复使用的按钮组件

/// Windows 11 Fluent 计算器按钮样式类型
enum CalcButtonVariant {
  /// 运算符/功能按钮 (浅色: #F9F9F9, 深色: #323232)
  operator,

  /// 数字键盘/十六进制/弹出菜单按钮 (浅色: #FFFFFF, 深色: #3B3B3B)
  number,

  /// 强调按钮 (= / 激活的 2nd / Hyp)
  accent,
}

/// 统一的 Windows 11 Fluent 按钮样式工具
class CalcButtonStyles {
  CalcButtonStyles._();

  static ButtonStyle of(
    BuildContext context, {
    CalcButtonVariant variant = CalcButtonVariant.operator,
    Color? backgroundColor,
    Color? foregroundColor,
    bool emphasized = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    Color resolveBg(Set<WidgetState> states) {
      final isDisabled = states.contains(WidgetState.disabled);
      final isPressed = states.contains(WidgetState.pressed);
      final isHovered = states.contains(WidgetState.hovered);

      if (variant == CalcButtonVariant.accent) {
        final base = backgroundColor ?? colorScheme.primary;
        if (isDisabled) return base.withValues(alpha: 0.45);
        if (isPressed) return base.withValues(alpha: 0.80);
        if (isHovered) return base.withValues(alpha: 0.90);
        return base;
      }

      if (emphasized && !isDisabled) {
        final tintAlpha = isPressed
            ? (isDark ? 0.22 : 0.14)
            : isHovered
            ? (isDark ? 0.18 : 0.11)
            : (isDark ? 0.14 : 0.08);
        final baseSurface = isDark
            ? const Color(0xFF323232)
            : const Color(0xFFF9F9F9);
        return Color.alphaBlend(
          colorScheme.primary.withValues(alpha: tintAlpha),
          baseSurface,
        );
      }

      if (backgroundColor != null) {
        if (isDisabled) return backgroundColor.withValues(alpha: 0.45);
        if (isPressed) {
          return Color.alphaBlend(
            (isDark ? Colors.black : Colors.black).withValues(alpha: 0.08),
            backgroundColor,
          );
        }
        if (isHovered) {
          return Color.alphaBlend(
            (isDark ? Colors.white : Colors.black).withValues(alpha: 0.04),
            backgroundColor,
          );
        }
        return backgroundColor;
      }

      if (variant == CalcButtonVariant.number) {
        if (isDark) {
          if (isDisabled) return const Color(0xFF282828);
          if (isPressed) return const Color(0xFF2A2A2A);
          if (isHovered) return const Color(0xFF323232);
          return const Color(0xFF3B3B3B);
        } else {
          if (isDisabled) return const Color(0xFFF6F6F6);
          if (isPressed) return const Color(0xFFF5F5F5);
          if (isHovered) return const Color(0xFFFCFCFC);
          return const Color(0xFFFFFFFF);
        }
      }

      // operator / function button
      if (isDark) {
        if (isDisabled) return const Color(0xFF282828);
        if (isPressed) return const Color(0xFF2D2D2D);
        if (isHovered) return const Color(0xFF3B3B3B);
        return const Color(0xFF323232);
      } else {
        if (isDisabled) return const Color(0xFFF5F5F5);
        if (isPressed) return const Color(0xFFEDEDED);
        if (isHovered) return const Color(0xFFF4F4F4);
        return const Color(0xFFF9F9F9);
      }
    }

    Color resolveFg(Set<WidgetState> states) {
      final isDisabled = states.contains(WidgetState.disabled);
      final isPressed = states.contains(WidgetState.pressed);
      if (variant == CalcButtonVariant.accent) {
        final fg = foregroundColor ?? colorScheme.onPrimary;
        if (isDisabled) return fg.withValues(alpha: 0.5);
        if (isPressed) return fg.withValues(alpha: 0.85);
        return fg;
      }
      final fg = foregroundColor ?? colorScheme.onSurface;
      if (isDisabled) return fg.withValues(alpha: 0.36);
      if (isPressed) return fg.withValues(alpha: 0.72);
      return fg;
    }

    BorderSide resolveSide(Set<WidgetState> states) {
      if (variant == CalcButtonVariant.accent) {
        return BorderSide.none;
      }
      if (emphasized && !states.contains(WidgetState.disabled)) {
        return BorderSide(
          color: colorScheme.primary.withValues(alpha: isDark ? 0.42 : 0.32),
          width: 0.9,
        );
      }
      final borderColor = isDark
          ? Colors.white.withValues(alpha: 0.065)
          : Colors.black.withValues(alpha: 0.08);
      return BorderSide(color: borderColor, width: 0.8);
    }

    return ButtonStyle(
      animationDuration: const Duration(milliseconds: 83),
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      minimumSize: const WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: WidgetStateProperty.resolveWith(
        (states) => RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: resolveSide(states),
        ),
      ),
      backgroundColor: WidgetStateProperty.resolveWith(resolveBg),
      foregroundColor: WidgetStateProperty.resolveWith(resolveFg),
    );
  }

  /// Subtle toolbar/memory/header button style matching WinUI SubtleButtonStyle
  static ButtonStyle subtle(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return ButtonStyle(
      animationDuration: const Duration(milliseconds: 83),
      elevation: const WidgetStatePropertyAll(0),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      minimumSize: const WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return Colors.transparent;
        if (states.contains(WidgetState.pressed)) {
          return isDark
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.black.withValues(alpha: 0.03);
        }
        if (states.contains(WidgetState.hovered)) {
          return isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04);
        }
        return Colors.transparent;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colorScheme.onSurface.withValues(alpha: 0.36);
        }
        return colorScheme.onSurface;
      }),
    );
  }
}

/// 计算器通用按钮
///
/// 默认使用 [CalcButtonVariant.operator]（函数/运算符按钮）。
/// 数字键盘按钮可通过 [variant] 设为 [CalcButtonVariant.number]。
class CalcButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final CalcButtonVariant variant;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool emphasized;
  final String? semanticsLabel;

  const CalcButton({
    super.key,
    this.onPressed,
    this.variant = CalcButtonVariant.operator,
    this.backgroundColor,
    this.foregroundColor,
    this.emphasized = false,
    this.semanticsLabel,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    Widget button = SizedBox.expand(
      child: FilledButton(
        onPressed: onPressed,
        style: CalcButtonStyles.of(
          context,
          variant: variant,
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          emphasized: emphasized,
        ),
        child: child,
      ),
    );
    if (semanticsLabel != null) {
      button = Semantics(
        button: true,
        enabled: onPressed != null,
        label: semanticsLabel,
        child: button,
      );
    }
    return button;
  }
}

/// 百分比按钮
class PercentButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const PercentButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CalcButton(
      onPressed: onPressed,
      semanticsLabel: '%',
      child: const Icon(CalculatorIcons.percent, size: 16),
    );
  }
}

/// 左括号按钮（使用内置 Text.rich 渲染下标计数，确保禁用态颜色自动继承）
class OpenParenthesisButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final int count;

  const OpenParenthesisButton({super.key, this.onPressed, this.count = 0});

  @override
  Widget build(BuildContext context) {
    return CalcButton(
      onPressed: onPressed,
      semanticsLabel: count == 0 ? '(' : '( $count',
      child: count == 0
          ? const Text('(', style: TextStyle(fontSize: 16))
          : Builder(
              builder: (innerContext) {
                final fg = DefaultTextStyle.of(innerContext).style.color;
                return Text.rich(
                  TextSpan(
                    text: '(',
                    style: TextStyle(fontSize: 16, color: fg),
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.bottom,
                        child: Transform.translate(
                          offset: const Offset(1, 2),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: fg,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

/// 右括号按钮
class CloseParenthesisButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const CloseParenthesisButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CalcButton(
      onPressed: onPressed,
      semanticsLabel: ')',
      child: const Text(')', style: TextStyle(fontSize: 16)),
    );
  }
}

/// 位翻转按钮
class BitFlipButton extends StatelessWidget {
  final int bitNumber;
  final bool isChecked;
  final bool isEnabled;
  final bool isSelected;
  final VoidCallback? onPressed;

  const BitFlipButton({
    super.key,
    required this.bitNumber,
    this.isChecked = false,
    this.isEnabled = true,
    this.isSelected = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: isEnabled,
      toggled: isChecked,
      label: 'Bit $bitNumber: ${isChecked ? 1 : 0}',
      child: SizedBox.expand(
        child: TextButton(
          onPressed: isEnabled ? onPressed : null,
          style: CalcButtonStyles.subtle(context),
          child: Text(
            isChecked ? '1' : '0',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: !isEnabled
                  ? colorScheme.onSurface.withValues(alpha: 0.28)
                  : isChecked
                  ? colorScheme.primary
                  : colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// 倒数按钮 (1/x)
class InvertButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const InvertButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CalcButton(
      onPressed: onPressed,
      semanticsLabel: '1/x',
      child: const Icon(CalculatorIcons.reciprocal, size: 17),
    );
  }
}

/// 平方按钮 (x²)
class XPower2Button extends StatelessWidget {
  final VoidCallback? onPressed;

  const XPower2Button({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CalcButton(
      onPressed: onPressed,
      semanticsLabel: 'x²',
      child: const Icon(CalculatorIcons.square, size: 17),
    );
  }
}

/// 平方根按钮 (√x)
class SquareRootButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const SquareRootButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CalcButton(
      onPressed: onPressed,
      semanticsLabel: '√x',
      child: const Icon(CalculatorIcons.squareRoot, size: 17),
    );
  }
}

/// 全键盘按钮
class FullKeypadButton extends StatelessWidget {
  final bool isSelected;
  final VoidCallback? onPressed;

  const FullKeypadButton({super.key, required this.isSelected, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox.expand(
      child: TextButton(
        onPressed: onPressed,
        style: CalcButtonStyles.subtle(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CalculatorIcons.fullKeypad,
              size: 18,
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            Container(
              height: 3,
              width: 16,
              margin: const EdgeInsets.only(top: 3),
              decoration: BoxDecoration(
                color: isSelected ? colorScheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 内存存储按钮
class MemStoreButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const MemStoreButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'MS',
      child: Tooltip(
        message: 'MS',
        child: SizedBox.expand(
          child: TextButton(
            onPressed: onPressed,
            style: CalcButtonStyles.subtle(context),
            child: const Icon(CalculatorIcons.memoryStore, size: 14),
          ),
        ),
      ),
    );
  }
}

/// 内存面板按钮
class MemoryPanelButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const MemoryPanelButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'M',
      child: Tooltip(
        message: 'M',
        child: SizedBox.expand(
          child: TextButton(
            onPressed: onPressed,
            style: CalcButtonStyles.subtle(context),
            child: const Icon(CalculatorIcons.showMemoryPanel, size: 14),
          ),
        ),
      ),
    );
  }
}

/// 位翻转模式按钮
///
/// 用于切换到位翻转模式的按钮
class BitFlipModeButton extends StatelessWidget {
  final bool isSelected;
  final VoidCallback? onPressed;

  const BitFlipModeButton({
    super.key,
    required this.isSelected,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox.expand(
      child: TextButton(
        onPressed: onPressed,
        style: CalcButtonStyles.subtle(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CalculatorIcons.bitFlip,
              size: 18,
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            Container(
              height: 3,
              width: 16,
              margin: const EdgeInsets.only(top: 3),
              decoration: BoxDecoration(
                color: isSelected ? colorScheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
