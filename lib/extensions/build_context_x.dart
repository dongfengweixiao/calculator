import 'package:material_ui/material_ui.dart';

extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;

  Size get mediaQuerySize => MediaQuery.sizeOf(this);

  // Matches Microsoft Calculator's LeftMinimal NavigationView:
  // navigation pane is always an overlay drawer so wide windows can dock
  // the History/Memory panel on the right.
  bool get showMasterPanel => false;
}
