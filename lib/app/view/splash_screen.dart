import 'package:material_ui/material_ui.dart';

import '../../common/view/header_bar.dart';
import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.body});

  final Widget? body;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: createLightTheme(color: kCalculatorAppDefaultColor),
      darkTheme: createDarkTheme(color: kCalculatorAppDefaultColor),
      title: '',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: supportedLocales,
      home: Scaffold(
        appBar: const HeaderBar(
          adaptive: false,
          includeBackButton: false,
          includeSidebarButton: false,
          backgroundColor: Colors.transparent,
        ),
        body:
            body ??
            const Center(
              child: SingleChildScrollView(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator.adaptive(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ),
    );
  }
}
