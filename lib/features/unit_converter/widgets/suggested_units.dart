import 'package:material_ui/material_ui.dart';

import '../../../core/utils/unit_icons.dart';
import '../../../l10n/l10n.dart';

/// 趣味换算建议展示组件（模仿微软计算器 SupplementaryResults）
///
/// 分两行显示：第一行「约等于」，第二行水平滚动展示趣味图标 + 数值 + 单位。
class SuggestedUnits extends StatelessWidget {
  final List<Map<String, dynamic>> suggestions;

  const SuggestedUnits({super.key, required this.suggestions});

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final secondaryColor = colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.aboutEqualTo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.15,
              color: secondaryColor,
            ),
          ),
          const SizedBox(height: 2),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: suggestions.length,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final item = suggestions[index];
                final value = item['value'] as String;
                final unit = item['unit'] as String;
                final unitId = item['unitId'] as int? ?? -1;
                final emoji = UnitIcons.getIcon(unitId);

                return Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (emoji.isNotEmpty) ...[
                          Text(
                            emoji,
                            style: const TextStyle(fontSize: 17, height: 1.1),
                          ),
                          const SizedBox(width: 5),
                        ],
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: value,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onSurface,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              TextSpan(
                                text: ' $unit',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: secondaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
