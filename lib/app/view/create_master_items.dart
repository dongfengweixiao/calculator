import 'package:material_ui/material_ui.dart';

import '../../common/page_ids.dart';
import '../../common/view/icons.dart';
import '../../core/config/converter_configs.dart';
import '../../core/theme/app_icons.dart';
import '../../features/calculators/programmer_calculator_page.dart';
import '../../features/calculators/scientific_calculator_page.dart';
import '../../features/calculators/standard_calculator_page.dart';
import '../../features/date_calculation/date_calculation_page.dart';
import '../../features/unit_converter/unit_converter_page.dart';
import '../../l10n/l10n.dart';
import '../../settings/view/settings_page.dart';
import 'master_item.dart';

Iterable<MasterItem> getAllMasterItems() => [
  ...permanentMasterItems,
  ?settingsMasterItem,
];

Iterable<MasterItem> permanentMasterItems = () {
  final items = <MasterItem>[
    // 计算器分组标题
    MasterItem(
      titleBuilder: (context) => Text(context.l10n.calculatorCategory),
      iconBuilder: (selected) => const SizedBox(),
      pageBuilder: (_) => const SizedBox.shrink(),
      pageId: 'calculator_title',
      isTitle: true,
    ),
    MasterItem(
      titleBuilder: (context) => Text(context.l10n.standardMode),
      iconBuilder: (selected) => const Icon(CalculatorIcons.standardCalculator),
      pageBuilder: (_) => const StandardCalculatorPage(),
      pageId: PageIDs.standard,
    ),
    MasterItem(
      titleBuilder: (context) => Text(context.l10n.scientificMode),
      iconBuilder: (selected) =>
          const Icon(CalculatorIcons.scientificCalculator),
      pageBuilder: (_) => const ScientificCalculatorPage(),
      pageId: PageIDs.scientific,
    ),
    MasterItem(
      titleBuilder: (context) => Text(context.l10n.programmerMode),
      iconBuilder: (selected) =>
          const Icon(CalculatorIcons.programmerCalculator),
      pageBuilder: (_) => const ProgrammerCalculatorPage(),
      pageId: PageIDs.programmer,
    ),
    MasterItem(
      titleBuilder: (context) => Text(context.l10n.dateCalculationMode),
      iconBuilder: (selected) => const Icon(CalculatorIcons.dateCalculation),
      pageBuilder: (_) => const DateCalculationPage(),
      pageId: PageIDs.dateCalculation,
    ),
    // 转换器分组标题
    MasterItem(
      titleBuilder: (context) => Text(context.l10n.converterCategory),
      iconBuilder: (selected) => const SizedBox(),
      pageBuilder: (_) => const SizedBox.shrink(),
      pageId: 'converter_title',
      isTitle: true,
    ),
  ];

  // 按微软计算器原始顺序添加所有单位转换器
  final converterTypes = ConverterConfigs.allTypes;
  for (final type in converterTypes) {
    final config = ConverterConfigs.get(type);
    items.add(
      MasterItem(
        titleBuilder: (context) => Text(localizedConverterTitle(context, type)),
        iconBuilder: (selected) => Icon(config.icon),
        pageBuilder: (_) => UnitConverterPage(config: config, type: type),
        pageId: 'converter_$type',
      ),
    );
  }

  return items;
}();

String localizedConverterTitle(BuildContext context, String type) {
  final l10n = context.l10n;
  return switch (type) {
    'volume' => l10n.volumeConverter,
    'length' => l10n.lengthConverter,
    'weight' => l10n.weightConverter,
    'temperature' => l10n.temperatureConverter,
    'energy' => l10n.energyConverter,
    'area' => l10n.areaConverter,
    'speed' => l10n.speedConverter,
    'time' => l10n.timeConverter,
    'power' => l10n.powerConverter,
    'data' => l10n.dataConverter,
    'pressure' => l10n.pressureConverter,
    'angle' => l10n.angleConverter,
    _ => type,
  };
}

MasterItem? settingsMasterItem = MasterItem(
  titleBuilder: (context) => Text(context.l10n.settings),
  iconBuilder: (selected) =>
      Icon(selected ? Iconz.settingsFilled : Iconz.settings),
  pageBuilder: (_) => const SettingsPage(),
  pageId: PageIDs.settings,
);