import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../extensions/target_platform_x.dart';
import '../../settings/settings_service.dart';
import '../../settings/shared_preferences_keys.dart';

class Iconz {
  static int get _iconSetIndex {
    final stored = di<SettingsService>().getInt(SPKeys.iconSetIndex);
    if (stored != null && stored >= 0 && stored < IconSet.values.length) {
      return stored;
    }
    return IconSet.platformDefaultIndex;
  }

  static bool get cupertino => _iconSetIndex == IconSet.cupertino.index;

  static IconData get dropdown =>
      cupertino ? Icons.keyboard_arrow_down : Icons.arrow_drop_down_rounded;

  static IconData get color =>
      cupertino ? Icons.palette_outlined : Icons.color_lens_rounded;

  static IconData get settings =>
      cupertino ? Icons.settings_outlined : Icons.settings_outlined;

  static IconData get settingsFilled =>
      cupertino ? Icons.settings : Icons.settings_rounded;

  static IconData get close =>
      cupertino ? Icons.close : Icons.clear_rounded;

  static IconData get goBack =>
      cupertino ? Icons.arrow_back_ios_new_rounded : Icons.arrow_back_rounded;

  static IconData get goNext =>
      cupertino ? Icons.arrow_forward_ios_rounded : Icons.arrow_forward_rounded;
}

enum IconSet {
  cupertino,
  material;

  static int get platformDefaultIndex {
    if (isMacOS || isIOS) return cupertino.index;
    return material.index;
  }
}
