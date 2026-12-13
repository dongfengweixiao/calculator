import 'package:flutter/services.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/page_ids.dart';
import '../../core/services/calculator_service.dart';
import '../../core/services/input/paste_parser.dart';
import '../../extensions/target_platform_x.dart';
import '../../features/calculators/calculator_model.dart';
import '../../l10n/l10n.dart';
import 'routing_manager.dart';

/// macOS 原生顶部系统菜单栏（应用菜单 / 编辑 / 计算器模式 / 窗口）
///
/// 非 macOS 平台直接透传 [child]，零运行时开销。
class MacOsMenuBar extends StatelessWidget with WatchItMixin {
  const MacOsMenuBar({super.key, required this.child});

  final Widget child;

  Future<void> _copyDisplay() async {
    final model = di<CalculatorModel>();
    final cleaned = PasteParser.cleanForCopy(
      model.display,
      isProgrammer: model.currentMode == CalculatorMode.programmer,
    );
    await Clipboard.setData(ClipboardData(text: cleaned));
  }

  Future<void> _pasteToDisplay() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text != null && text.isNotEmpty) {
      di<CalculatorModel>().pasteText(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isMacOS) return child;

    final l10n = context.l10n;
    final isAlwaysOnTop = watchPropertyValue(
      (CalculatorModel m) => m.isAlwaysOnTop,
    );
    final selectedPage = watchPropertyValue(
      (RoutingManager m) => m.selectedPageId,
    );
    final isChinese = Localizations.localeOf(context).languageCode == 'zh';

    void navigate(String pageId) {
      if (isAlwaysOnTop) return;
      di<RoutingManager>().push(pageId: pageId);
    }

    return PlatformMenuBar(
      menus: [
        PlatformMenu(
          label: l10n.appTitle,
          menus: [
            const PlatformProvidedMenuItem(
              type: PlatformProvidedMenuItemType.about,
            ),
            PlatformMenuItemGroup(
              members: [
                PlatformMenuItem(
                  label: l10n.settings,
                  shortcut: const SingleActivator(
                    LogicalKeyboardKey.comma,
                    meta: true,
                  ),
                  onSelected: isAlwaysOnTop
                      ? null
                      : () => di<RoutingManager>().push(
                          pageId: PageIDs.settings,
                        ),
                ),
              ],
            ),
            const PlatformMenuItemGroup(
              members: [
                PlatformProvidedMenuItem(
                  type: PlatformProvidedMenuItemType.hide,
                ),
                PlatformProvidedMenuItem(
                  type: PlatformProvidedMenuItemType.hideOtherApplications,
                ),
                PlatformProvidedMenuItem(
                  type: PlatformProvidedMenuItemType.showAllApplications,
                ),
              ],
            ),
            const PlatformMenuItemGroup(
              members: [
                PlatformProvidedMenuItem(
                  type: PlatformProvidedMenuItemType.quit,
                ),
              ],
            ),
          ],
        ),
        PlatformMenu(
          label: isChinese ? '编辑' : 'Edit',
          menus: [
            PlatformMenuItem(
              label: l10n.copy,
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyC,
                meta: true,
              ),
              onSelected: _copyDisplay,
            ),
            PlatformMenuItem(
              label: l10n.paste,
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyV,
                meta: true,
              ),
              onSelected: _pasteToDisplay,
            ),
          ],
        ),
        PlatformMenu(
          label: l10n.calculatorCategory,
          menus: [
            PlatformMenuItemGroup(
              members: [
                PlatformMenuItem(
                  label: l10n.standardMode,
                  shortcut: const SingleActivator(
                    LogicalKeyboardKey.digit1,
                    alt: true,
                  ),
                  onSelected: isAlwaysOnTop
                      ? null
                      : () => navigate(PageIDs.standard),
                ),
                PlatformMenuItem(
                  label: l10n.scientificMode,
                  shortcut: const SingleActivator(
                    LogicalKeyboardKey.digit2,
                    alt: true,
                  ),
                  onSelected: isAlwaysOnTop
                      ? null
                      : () => navigate(PageIDs.scientific),
                ),
                PlatformMenuItem(
                  label: l10n.programmerMode,
                  shortcut: const SingleActivator(
                    LogicalKeyboardKey.digit3,
                    alt: true,
                  ),
                  onSelected: isAlwaysOnTop
                      ? null
                      : () => navigate(PageIDs.programmer),
                ),
                PlatformMenuItem(
                  label: l10n.dateCalculationMode,
                  shortcut: const SingleActivator(
                    LogicalKeyboardKey.digit4,
                    alt: true,
                  ),
                  onSelected: isAlwaysOnTop
                      ? null
                      : () => navigate(PageIDs.dateCalculation),
                ),
              ],
            ),
            PlatformMenuItemGroup(
              members: [
                PlatformMenuItem(
                  label: isAlwaysOnTop ? l10n.backToFullView : l10n.keepOnTop,
                  shortcut: const SingleActivator(
                    LogicalKeyboardKey.arrowUp,
                    alt: true,
                  ),
                  onSelected: selectedPage == PageIDs.standard
                      ? () => di<CalculatorModel>().toggleAlwaysOnTop()
                      : null,
                ),
              ],
            ),
          ],
        ),
        PlatformMenu(
          label: isChinese ? '窗口' : 'Window',
          menus: const [
            PlatformProvidedMenuItem(
              type: PlatformProvidedMenuItemType.minimizeWindow,
            ),
            PlatformProvidedMenuItem(
              type: PlatformProvidedMenuItemType.zoomWindow,
            ),
            PlatformProvidedMenuItem(
              type: PlatformProvidedMenuItemType.toggleFullScreen,
            ),
          ],
        ),
      ],
      child: child,
    );
  }
}
