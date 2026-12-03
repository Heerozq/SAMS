import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('mr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Kisan SAMS'**
  String get appTitle;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @sensors.
  ///
  /// In en, this message translates to:
  /// **'Sensors'**
  String get sensors;

  /// No description provided for @crops.
  ///
  /// In en, this message translates to:
  /// **'Crops'**
  String get crops;

  /// No description provided for @weather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weather;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @chatbot.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get chatbot;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @market.
  ///
  /// In en, this message translates to:
  /// **'Market Prices'**
  String get market;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// No description provided for @soilMoisture.
  ///
  /// In en, this message translates to:
  /// **'Soil Moisture'**
  String get soilMoisture;

  /// No description provided for @heatIndex.
  ///
  /// In en, this message translates to:
  /// **'Heat Index'**
  String get heatIndex;

  /// No description provided for @rainStatus.
  ///
  /// In en, this message translates to:
  /// **'Rain Status'**
  String get rainStatus;

  /// No description provided for @noRain.
  ///
  /// In en, this message translates to:
  /// **'No Rain'**
  String get noRain;

  /// No description provided for @rainDetected.
  ///
  /// In en, this message translates to:
  /// **'Rain Detected'**
  String get rainDetected;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @forecast.
  ///
  /// In en, this message translates to:
  /// **'Forecast'**
  String get forecast;

  /// No description provided for @feelsLike.
  ///
  /// In en, this message translates to:
  /// **'Feels like'**
  String get feelsLike;

  /// No description provided for @soilType.
  ///
  /// In en, this message translates to:
  /// **'Soil Type'**
  String get soilType;

  /// No description provided for @cropType.
  ///
  /// In en, this message translates to:
  /// **'Crop Type'**
  String get cropType;

  /// No description provided for @season.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get season;

  /// No description provided for @kharifSeason.
  ///
  /// In en, this message translates to:
  /// **'Kharif (Jun-Oct)'**
  String get kharifSeason;

  /// No description provided for @rabiSeason.
  ///
  /// In en, this message translates to:
  /// **'Rabi (Oct-Mar)'**
  String get rabiSeason;

  /// No description provided for @zaidSeason.
  ///
  /// In en, this message translates to:
  /// **'Zaid (Mar-Jun)'**
  String get zaidSeason;

  /// No description provided for @clay.
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get clay;

  /// No description provided for @sandy.
  ///
  /// In en, this message translates to:
  /// **'Sandy'**
  String get sandy;

  /// No description provided for @loamy.
  ///
  /// In en, this message translates to:
  /// **'Loamy'**
  String get loamy;

  /// No description provided for @silt.
  ///
  /// In en, this message translates to:
  /// **'Silt'**
  String get silt;

  /// No description provided for @peat.
  ///
  /// In en, this message translates to:
  /// **'Peat'**
  String get peat;

  /// No description provided for @chalky.
  ///
  /// In en, this message translates to:
  /// **'Chalky'**
  String get chalky;

  /// No description provided for @askQuestion.
  ///
  /// In en, this message translates to:
  /// **'Ask a question...'**
  String get askQuestion;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get hindi;

  /// No description provided for @gujarati.
  ///
  /// In en, this message translates to:
  /// **'ગુજરાતી'**
  String get gujarati;

  /// No description provided for @marathi.
  ///
  /// In en, this message translates to:
  /// **'मराठी'**
  String get marathi;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Language'**
  String get chooseLanguage;

  /// No description provided for @chooseLanguageDesc.
  ///
  /// In en, this message translates to:
  /// **'Select the language you are comfortable with.'**
  String get chooseLanguageDesc;

  /// No description provided for @farmProfileSetup.
  ///
  /// In en, this message translates to:
  /// **'Farm Profile Setup'**
  String get farmProfileSetup;

  /// No description provided for @whereIsFarm.
  ///
  /// In en, this message translates to:
  /// **'Where is your farm located?'**
  String get whereIsFarm;

  /// No description provided for @whereIsFarmDesc.
  ///
  /// In en, this message translates to:
  /// **'This helps us fetch accurate market prices and weather forecasts.'**
  String get whereIsFarmDesc;

  /// No description provided for @detectAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Detect Automatically'**
  String get detectAutomatically;

  /// No description provided for @detecting.
  ///
  /// In en, this message translates to:
  /// **'Detecting...'**
  String get detecting;

  /// No description provided for @stateLabel.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stateLabel;

  /// No description provided for @stateHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Gujarat, Maharashtra'**
  String get stateHint;

  /// No description provided for @districtLabel.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get districtLabel;

  /// No description provided for @districtHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Ahmedabad, Pune'**
  String get districtHint;

  /// No description provided for @tellAboutLand.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your land'**
  String get tellAboutLand;

  /// No description provided for @tellAboutLandDesc.
  ///
  /// In en, this message translates to:
  /// **'Soil type and farm size determine what crops are viable.'**
  String get tellAboutLandDesc;

  /// No description provided for @landAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Land Area (in acres)'**
  String get landAreaLabel;

  /// No description provided for @primarySoilType.
  ///
  /// In en, this message translates to:
  /// **'Primary Soil Type'**
  String get primarySoilType;

  /// No description provided for @selectSoilType.
  ///
  /// In en, this message translates to:
  /// **'Select Soil Type'**
  String get selectSoilType;

  /// No description provided for @waterResources.
  ///
  /// In en, this message translates to:
  /// **'Water Resources'**
  String get waterResources;

  /// No description provided for @waterResourcesDesc.
  ///
  /// In en, this message translates to:
  /// **'Irrigation is the biggest factor in crop success.'**
  String get waterResourcesDesc;

  /// No description provided for @primaryIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Primary Irrigation Source'**
  String get primaryIrrigation;

  /// No description provided for @selectSource.
  ///
  /// In en, this message translates to:
  /// **'Select Source'**
  String get selectSource;

  /// No description provided for @overallWater.
  ///
  /// In en, this message translates to:
  /// **'Overall Water Availability'**
  String get overallWater;

  /// No description provided for @selectAvailability.
  ///
  /// In en, this message translates to:
  /// **'Select Availability'**
  String get selectAvailability;

  /// No description provided for @investmentRisk.
  ///
  /// In en, this message translates to:
  /// **'Investment & Risk'**
  String get investmentRisk;

  /// No description provided for @investmentRiskDesc.
  ///
  /// In en, this message translates to:
  /// **'Help us suggest crops that match your budget.'**
  String get investmentRiskDesc;

  /// No description provided for @budgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Available Budget (₹ per acre)'**
  String get budgetLabel;

  /// No description provided for @riskAppetite.
  ///
  /// In en, this message translates to:
  /// **'Risk Appetite'**
  String get riskAppetite;

  /// No description provided for @selectRiskLevel.
  ///
  /// In en, this message translates to:
  /// **'Select Risk Level'**
  String get selectRiskLevel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @finishSetup.
  ///
  /// In en, this message translates to:
  /// **'Finish Setup'**
  String get finishSetup;

  /// No description provided for @well.
  ///
  /// In en, this message translates to:
  /// **'Well'**
  String get well;

  /// No description provided for @borewell.
  ///
  /// In en, this message translates to:
  /// **'Borewell'**
  String get borewell;

  /// No description provided for @canal.
  ///
  /// In en, this message translates to:
  /// **'Canal'**
  String get canal;

  /// No description provided for @rainFed.
  ///
  /// In en, this message translates to:
  /// **'Rain-fed'**
  String get rainFed;

  /// No description provided for @dripIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Drip Irrigation'**
  String get dripIrrigation;

  /// No description provided for @scarce.
  ///
  /// In en, this message translates to:
  /// **'Scarce'**
  String get scarce;

  /// No description provided for @limited.
  ///
  /// In en, this message translates to:
  /// **'Limited'**
  String get limited;

  /// No description provided for @adequate.
  ///
  /// In en, this message translates to:
  /// **'Adequate'**
  String get adequate;

  /// No description provided for @abundant.
  ///
  /// In en, this message translates to:
  /// **'Abundant'**
  String get abundant;

  /// No description provided for @conservative.
  ///
  /// In en, this message translates to:
  /// **'Conservative (Low Risk)'**
  String get conservative;

  /// No description provided for @moderate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get moderate;

  /// No description provided for @aggressive.
  ///
  /// In en, this message translates to:
  /// **'Aggressive (High Risk)'**
  String get aggressive;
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
      <String>['en', 'gu', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
