import 'package:material_ui/material_ui.dart';
import 'package:system_theme/system_theme.dart';

import 'app/view/calculator_app.dart';
import 'extensions/target_platform_x.dart';
import 'register.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (isWindows) {
    await SystemTheme.accentColor.load();
  }

  registerDependencies();

  runApp(const CalculatorApp());
}
