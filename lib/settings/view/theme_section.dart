import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/view/common_widgets.dart';
import '../../common/view/icons.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/theme_mode_x.dart';
import '../../l10n/l10n.dart';
import '../settings_model.dart';
import 'theme_tile.dart';

/// 容器可用宽度低于该阈值（约对应窗口宽 < 420px）时，主题模式切换为下拉选择器以节省垂直空间
const double _kCompactThemeSelectorBreakpoint = 380.0;

class ThemeSection extends StatelessWidget with WatchItMixin {
  const ThemeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final model = di<SettingsModel>();
    final l10n = context.l10n;
    final themeIndex = watchPropertyValue((SettingsModel m) => m.themeIndex);
    final useCustomThemeColor = watchPropertyValue(
      (SettingsModel m) => m.useCustomThemeColor,
    );
    final customThemeColor = watchPropertyValue(
      (SettingsModel m) => m.customThemeColor,
    );

    final currentThemeIndex = themeIndex.clamp(0, ThemeMode.values.length - 1);
    final color = customThemeColor == null
        ? kCalculatorAppDefaultColor
        : Color(customThemeColor);

    return SettingsSection(
      margin: const EdgeInsets.only(
        left: kLargestSpace,
        top: kLargestSpace,
        right: kLargestSpace,
      ),
      headline: Text(l10n.theme),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < _kCompactThemeSelectorBreakpoint) {
                return ListTile(
                  title: Text(l10n.theme),
                  trailing: DropdownButtonHideUnderline(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(kButtonRadius),
                        border: Border.all(
                          color: context.colorScheme.outlineVariant,
                        ),
                      ),
                      child: DropdownButton<int>(
                        value: currentThemeIndex,
                        isDense: true,
                        borderRadius: BorderRadius.circular(kButtonRadius),
                        icon: const Icon(
                          Icons.arrow_drop_down_rounded,
                          size: 20,
                        ),
                        items: [
                          for (var i = 0; i < ThemeMode.values.length; ++i)
                            DropdownMenuItem<int>(
                              value: i,
                              child: Text(ThemeMode.values[i].localize(l10n)),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            model.setThemeIndex(value);
                          }
                        },
                      ),
                    ),
                  ),
                );
              }

              return Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: kLargestSpace),
                  child: Wrap(
                    spacing: kLargestSpace,
                    children: [
                      for (var i = 0; i < ThemeMode.values.length; ++i)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _SelectableThemeContainer(
                              selected: currentThemeIndex == i,
                              onTap: () => model.setThemeIndex(i),
                              selectionColor: context.theme.colorScheme.primary,
                              child: ThemeTile(ThemeMode.values[i]),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(ThemeMode.values[i].localize(l10n)),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          ListTile(
            title: Text(l10n.useCustomThemeColorTitle),
            subtitle: Text(l10n.useCustomThemeColorDescription),
            trailing: CommonSwitch(
              onChanged: model.setUseCustomThemeColor,
              value: useCustomThemeColor,
            ),
          ),
          if (useCustomThemeColor)
            ListTile(
              trailing: ElevatedButton.icon(
                icon: Icon(Iconz.color, color: color),
                label: Text(l10n.selectColor),
                onPressed: () async {
                  // 点击色块或色轮松手时通过 onColorChangeEnd 即时生效预览，
                  // 避免拖拽每帧刷盘；取消时恢复原色，确认时持久化最终颜色
                  final initialCustomColor = customThemeColor;
                  var draftColor = color;
                  final confirmed =
                      await ColorPicker(
                        color: draftColor,
                        onColorChanged: (Color newColor) =>
                            draftColor = newColor,
                        onColorChangeEnd: (Color newColor) {
                          draftColor = newColor;
                          di<SettingsModel>().setCustomThemeColor(
                            newColor.toARGB32(),
                          );
                        },
                        width: 40,
                        height: 40,
                        borderRadius: 4,
                        spacing: 5,
                        runSpacing: 5,
                        wheelDiameter: 155,
                        heading: Text(
                          l10n.selectColor,
                          style: theme.textTheme.titleMedium,
                        ),
                        subheading: Text(
                          l10n.selectColorShade,
                          style: theme.textTheme.titleMedium,
                        ),
                        wheelSubheading: Text(
                          l10n.selectColorAndItsShades,
                          style: theme.textTheme.titleMedium,
                        ),
                        showMaterialName: true,
                        showColorName: true,
                        showColorCode: true,
                        copyPasteBehavior: const ColorPickerCopyPasteBehavior(
                          longPressMenu: true,
                        ),
                        materialNameTextStyle: theme.textTheme.bodySmall,
                        colorNameTextStyle: theme.textTheme.bodySmall,
                        colorCodeTextStyle: theme.textTheme.bodyMedium,
                        colorCodePrefixStyle: theme.textTheme.bodySmall,
                        selectedPickerTypeColor: theme.colorScheme.primary,
                        pickersEnabled: const <ColorPickerType, bool>{
                          ColorPickerType.both: false,
                          ColorPickerType.primary: true,
                          ColorPickerType.accent: true,
                          ColorPickerType.bw: false,
                          ColorPickerType.custom: true,
                          ColorPickerType.wheel: true,
                        },
                      ).showPickerDialog(
                        context,
                        barrierDismissible: false,
                        actionsPadding: const EdgeInsets.all(16),
                        constraints: const BoxConstraints(
                          minHeight: 480,
                          minWidth: 300,
                          maxWidth: 320,
                        ),
                      );
                  if (confirmed) {
                    di<SettingsModel>().setCustomThemeColor(
                      draftColor.toARGB32(),
                    );
                  } else {
                    di<SettingsModel>().setCustomThemeColor(initialCustomColor);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SelectableThemeContainer extends StatelessWidget {
  const _SelectableThemeContainer({
    required this.selected,
    required this.onTap,
    required this.selectionColor,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Color selectionColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(15);
    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(
              color: selected ? selectionColor : Colors.transparent,
              width: 2,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
