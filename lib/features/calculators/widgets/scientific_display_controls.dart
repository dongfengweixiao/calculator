import 'package:material_ui/material_ui.dart';

import '../angle_mode_types.dart';
import 'shared_buttons.dart';

/// 科学计算器显示控件行（DEG/RAD/GRAD 与 F-E）
class ScientificDisplayControls extends StatelessWidget {
  final VoidCallback? onDegree;
  final VoidCallback? onRadian;
  final VoidCallback? onGrads;
  final VoidCallback? onFtoE;
  final AngleMode angleMode;
  final bool isFtoEActive;
  final bool isFtoEEnabled;
  final bool hasError;

  const ScientificDisplayControls({
    super.key,
    this.onDegree,
    this.onRadian,
    this.onGrads,
    this.onFtoE,
    this.angleMode = AngleMode.degree,
    this.isFtoEActive = false,
    this.isFtoEEnabled = true,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const maxSlotWidth = 80.0;
          final slotWidth = (constraints.maxWidth / 6).clamp(0.0, maxSlotWidth);
          return Row(
            children: [
              SizedBox(
                width: slotWidth,
                height: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: CalculatorScientificAngleButtons(
                    angleMode: angleMode,
                    onDegree: hasError ? null : onDegree,
                    onRadian: hasError ? null : onRadian,
                    onGrads: hasError ? null : onGrads,
                  ),
                ),
              ),
              SizedBox(
                width: slotWidth,
                height: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: FtoEButton(
                    onPressed: (hasError || !isFtoEEnabled) ? null : onFtoE,
                    isActive: isFtoEActive,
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

/// 角度模式切换按钮组
///
/// 循环切换: Degree → Radian → Grads → Degree → ...
class CalculatorScientificAngleButtons extends StatelessWidget {
  final AngleMode angleMode;
  final VoidCallback? onDegree;
  final VoidCallback? onRadian;
  final VoidCallback? onGrads;

  const CalculatorScientificAngleButtons({
    super.key,
    this.angleMode = AngleMode.degree,
    this.onDegree,
    this.onRadian,
    this.onGrads,
  });

  @override
  Widget build(BuildContext context) {
    return switch (angleMode) {
      AngleMode.degree => DegreeButton(onPressed: onRadian),
      AngleMode.radian => RadianButton(onPressed: onGrads),
      AngleMode.grads => GradsButton(onPressed: onDegree),
    };
  }
}

/// DEG 度按钮
class DegreeButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const DegreeButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'DEG',
      child: SizedBox.expand(
        child: TextButton(
          onPressed: onPressed,
          style: CalcButtonStyles.subtle(context),
          child: const Text(
            'DEG',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}

/// RAD 弧度按钮
class RadianButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const RadianButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'RAD',
      child: SizedBox.expand(
        child: TextButton(
          onPressed: onPressed,
          style: CalcButtonStyles.subtle(context),
          child: const Text(
            'RAD',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}

/// GRAD 梯度按钮
class GradsButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const GradsButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'GRAD',
      child: SizedBox.expand(
        child: TextButton(
          onPressed: onPressed,
          style: CalcButtonStyles.subtle(context),
          child: const Text(
            'GRAD',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}

/// F-E 科学记数法切换按钮
class FtoEButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isActive;

  const FtoEButton({super.key, this.onPressed, this.isActive = false});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      toggled: isActive,
      label: 'F-E',
      child: SizedBox.expand(
        child: TextButton(
          onPressed: onPressed,
          style: CalcButtonStyles.subtle(context),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'F-E',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              Container(
                height: 3,
                width: 16,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: isActive ? colorScheme.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
