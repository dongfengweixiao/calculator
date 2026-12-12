import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @selectIconThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Select icon theme'**
  String get selectIconThemeTitle;

  /// No description provided for @selectIconThemeDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose an icon theme for the application.'**
  String get selectIconThemeDescription;

  /// No description provided for @useCustomThemeColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Use custom accent color'**
  String get useCustomThemeColorTitle;

  /// No description provided for @useCustomThemeColorDescription.
  ///
  /// In en, this message translates to:
  /// **'Use a custom accent color for the current theme.'**
  String get useCustomThemeColorDescription;

  /// No description provided for @selectColor.
  ///
  /// In en, this message translates to:
  /// **'Select color'**
  String get selectColor;

  /// No description provided for @selectColorShade.
  ///
  /// In en, this message translates to:
  /// **'Select color shade'**
  String get selectColorShade;

  /// No description provided for @selectColorAndItsShades.
  ///
  /// In en, this message translates to:
  /// **'Select a color and its shades'**
  String get selectColorAndItsShades;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @contributors.
  ///
  /// In en, this message translates to:
  /// **'Contributors'**
  String get contributors;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get license;

  /// No description provided for @dependencies.
  ///
  /// In en, this message translates to:
  /// **'Dependencies'**
  String get dependencies;

  /// No description provided for @acknowledgementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Acknowledgements'**
  String get acknowledgementsTitle;

  /// No description provided for @copyrightNotice.
  ///
  /// In en, this message translates to:
  /// **'Copyright by Dee HY - all rights reserved.'**
  String get copyrightNotice;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get appTitle;

  /// No description provided for @calculatorCategory.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get calculatorCategory;

  /// No description provided for @converterCategory.
  ///
  /// In en, this message translates to:
  /// **'Converter'**
  String get converterCategory;

  /// No description provided for @standardMode.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standardMode;

  /// No description provided for @scientificMode.
  ///
  /// In en, this message translates to:
  /// **'Scientific'**
  String get scientificMode;

  /// No description provided for @programmerMode.
  ///
  /// In en, this message translates to:
  /// **'Programmer'**
  String get programmerMode;

  /// No description provided for @dateCalculationMode.
  ///
  /// In en, this message translates to:
  /// **'Date calculation'**
  String get dateCalculationMode;

  /// No description provided for @volumeConverter.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volumeConverter;

  /// No description provided for @lengthConverter.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get lengthConverter;

  /// No description provided for @weightConverter.
  ///
  /// In en, this message translates to:
  /// **'Weight and mass'**
  String get weightConverter;

  /// No description provided for @temperatureConverter.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperatureConverter;

  /// No description provided for @energyConverter.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get energyConverter;

  /// No description provided for @areaConverter.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get areaConverter;

  /// No description provided for @speedConverter.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speedConverter;

  /// No description provided for @timeConverter.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeConverter;

  /// No description provided for @powerConverter.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get powerConverter;

  /// No description provided for @dataConverter.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataConverter;

  /// No description provided for @pressureConverter.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get pressureConverter;

  /// No description provided for @angleConverter.
  ///
  /// In en, this message translates to:
  /// **'Angle'**
  String get angleConverter;

  /// No description provided for @historyTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTab;

  /// No description provided for @memoryTab.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get memoryTab;

  /// No description provided for @noHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'There\'s no history yet.'**
  String get noHistoryYet;

  /// No description provided for @nothingInMemory.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing saved in memory.'**
  String get nothingInMemory;

  /// No description provided for @clearAllHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear all history'**
  String get clearAllHistory;

  /// No description provided for @clearAllMemory.
  ///
  /// In en, this message translates to:
  /// **'Clear all memory'**
  String get clearAllMemory;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @keepOnTop.
  ///
  /// In en, this message translates to:
  /// **'Keep on top'**
  String get keepOnTop;

  /// No description provided for @backToFullView.
  ///
  /// In en, this message translates to:
  /// **'Back to full view'**
  String get backToFullView;

  /// No description provided for @openNavigation.
  ///
  /// In en, this message translates to:
  /// **'Open navigation'**
  String get openNavigation;

  /// No description provided for @trigonometry.
  ///
  /// In en, this message translates to:
  /// **'Trigonometry'**
  String get trigonometry;

  /// No description provided for @function.
  ///
  /// In en, this message translates to:
  /// **'Function'**
  String get function;

  /// No description provided for @bitwise.
  ///
  /// In en, this message translates to:
  /// **'Bitwise'**
  String get bitwise;

  /// No description provided for @bitShift.
  ///
  /// In en, this message translates to:
  /// **'Bit shift'**
  String get bitShift;

  /// No description provided for @arithmeticShift.
  ///
  /// In en, this message translates to:
  /// **'Arithmetic shift'**
  String get arithmeticShift;

  /// No description provided for @logicalShift.
  ///
  /// In en, this message translates to:
  /// **'Logical shift'**
  String get logicalShift;

  /// No description provided for @rotateCircularShift.
  ///
  /// In en, this message translates to:
  /// **'Rotate circular shift'**
  String get rotateCircularShift;

  /// No description provided for @rotateCarryShift.
  ///
  /// In en, this message translates to:
  /// **'Rotate through carry circular shift'**
  String get rotateCarryShift;

  /// No description provided for @aboutEqualTo.
  ///
  /// In en, this message translates to:
  /// **'About equal to'**
  String get aboutEqualTo;

  /// No description provided for @differenceBetweenDates.
  ///
  /// In en, this message translates to:
  /// **'Difference between dates'**
  String get differenceBetweenDates;

  /// No description provided for @addOrSubtractDays.
  ///
  /// In en, this message translates to:
  /// **'Add or subtract days'**
  String get addOrSubtractDays;

  /// No description provided for @fromDate.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromDate;

  /// No description provided for @toDate.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toDate;

  /// No description provided for @difference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get difference;

  /// No description provided for @sameDates.
  ///
  /// In en, this message translates to:
  /// **'Same dates'**
  String get sameDates;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @subtract.
  ///
  /// In en, this message translates to:
  /// **'Subtract'**
  String get subtract;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get years;

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get months;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @dateOutOfBounds.
  ///
  /// In en, this message translates to:
  /// **'Date out of range'**
  String get dateOutOfBounds;

  /// No description provided for @unitYearSingular.
  ///
  /// In en, this message translates to:
  /// **'year'**
  String get unitYearSingular;

  /// No description provided for @unitYearPlural.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get unitYearPlural;

  /// No description provided for @unitMonthSingular.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get unitMonthSingular;

  /// No description provided for @unitMonthPlural.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get unitMonthPlural;

  /// No description provided for @unitWeekSingular.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get unitWeekSingular;

  /// No description provided for @unitWeekPlural.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get unitWeekPlural;

  /// No description provided for @unitDaySingular.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get unitDaySingular;

  /// No description provided for @unitDayPlural.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get unitDayPlural;

  /// No description provided for @fullKeypad.
  ///
  /// In en, this message translates to:
  /// **'Full keypad'**
  String get fullKeypad;

  /// No description provided for @bitTogglingKeypad.
  ///
  /// In en, this message translates to:
  /// **'Bit toggling keypad'**
  String get bitTogglingKeypad;

  /// No description provided for @errorDivideByZero.
  ///
  /// In en, this message translates to:
  /// **'Cannot divide by zero'**
  String get errorDivideByZero;

  /// No description provided for @errorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Invalid input'**
  String get errorInvalidInput;

  /// No description provided for @errorResultUndefined.
  ///
  /// In en, this message translates to:
  /// **'Result is undefined'**
  String get errorResultUndefined;

  /// No description provided for @errorOverflow.
  ///
  /// In en, this message translates to:
  /// **'Overflow'**
  String get errorOverflow;

  /// No description provided for @errorNotEnoughMemory.
  ///
  /// In en, this message translates to:
  /// **'Not enough memory'**
  String get errorNotEnoughMemory;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
