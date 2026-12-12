import 'package:material_ui/material_ui.dart';

import '../../extensions/build_context_x.dart';
import 'icons.dart';
import 'ui_constants.dart';

class CommonSwitch extends StatelessWidget {
  const CommonSwitch({super.key, required this.value, this.onChanged});

  final bool value;
  final void Function(bool)? onChanged;

  @override
  Widget build(BuildContext context) {
    return Switch(value: value, onChanged: onChanged);
  }
}

class CommonCheckBox extends StatelessWidget {
  const CommonCheckBox({super.key, required this.value, this.onChanged});

  final bool value;
  final void Function(bool?)? onChanged;

  @override
  Widget build(BuildContext context) {
    return Checkbox(value: value, onChanged: onChanged);
  }
}

class DialogTitleBar extends StatelessWidget implements PreferredSizeWidget {
  const DialogTitleBar({
    super.key,
    this.title,
    this.leading,
    this.backgroundColor,
    this.isClosable = true,
    this.onClose,
  });

  final Widget? title;
  final Widget? leading;
  final Color? backgroundColor;
  final bool isClosable;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: kToolbarHeight,
      padding: const EdgeInsets.symmetric(horizontal: kMediumSpace),
      color: backgroundColor ?? Colors.transparent,
      child: Row(
        children: [
          ?leading,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: kMediumSpace),
              child: DefaultTextStyle(
                style:
                    context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ) ??
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
                child: title ?? const SizedBox.shrink(),
              ),
            ),
          ),
          if (isClosable)
            IconButton(
              icon: Icon(Iconz.close),
              onPressed: onClose ?? () => Navigator.of(context).maybePop(),
            ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.headline,
    required this.child,
    this.margin,
  });

  final Widget headline;
  final Widget child;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: kMediumSpace),
            child: DefaultTextStyle(
              style:
                  context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ) ??
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              child: headline,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(kContainerRadius),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        ],
      ),
    );
  }
}
