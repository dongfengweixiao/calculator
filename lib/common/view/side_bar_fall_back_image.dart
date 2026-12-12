import 'package:material_ui/material_ui.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/theme_data_x.dart';
import 'theme.dart';

class SideBarFallBackImage extends StatelessWidget {
  const SideBarFallBackImage({
    super.key,
    required this.child,
    this.color,
    this.width,
    this.height,
  });

  final Widget child;
  final Color? color;
  final double? width, height;

  @override
  Widget build(BuildContext context) {
    final baseColor = color ?? context.theme.colorScheme.primary;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            baseColor.scale(lightness: 0.1).withValues(alpha: 0.4),
            baseColor.scale(lightness: 0.6).withValues(alpha: 0.4),
          ],
        ),
      ),
      width: width ?? sideBarImageSize,
      height: height ?? sideBarImageSize,
      child: child,
    );
  }
}
