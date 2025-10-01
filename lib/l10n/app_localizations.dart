import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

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
    Locale('id'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'EL-UHF-RH03 Reader'**
  String get appTitle;

  /// No description provided for @exportTags.
  ///
  /// In en, this message translates to:
  /// **'Export tags'**
  String get exportTags;

  /// No description provided for @bulkWriteEPCs.
  ///
  /// In en, this message translates to:
  /// **'Bulk Write EPCs'**
  String get bulkWriteEPCs;

  /// No description provided for @readerSettings.
  ///
  /// In en, this message translates to:
  /// **'Reader settings'**
  String get readerSettings;

  /// No description provided for @stopScanningBeforeAccessing.
  ///
  /// In en, this message translates to:
  /// **'Please stop scanning before accessing {feature}'**
  String stopScanningBeforeAccessing(Object feature);

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @print.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get print;

  /// No description provided for @exportTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Tags'**
  String get exportTagsTitle;

  /// No description provided for @exportTagsDescription.
  ///
  /// In en, this message translates to:
  /// **'Select format for tag data export:'**
  String get exportTagsDescription;

  /// No description provided for @exportAsCSV.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get exportAsCSV;

  /// No description provided for @exportAsJSON.
  ///
  /// In en, this message translates to:
  /// **'Export as JSON'**
  String get exportAsJSON;

  /// No description provided for @exportingTags.
  ///
  /// In en, this message translates to:
  /// **'Exporting tags...'**
  String get exportingTags;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export successful: {path}'**
  String exportSuccess(Object path);

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(Object error);

  /// No description provided for @openFile.
  ///
  /// In en, this message translates to:
  /// **'Open File'**
  String get openFile;

  /// No description provided for @scanningStatus.
  ///
  /// In en, this message translates to:
  /// **'Scanning Status: {status}'**
  String scanningStatus(Object status);

  /// No description provided for @scanningActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get scanningActive;

  /// No description provided for @scanningStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get scanningStopped;

  /// No description provided for @totalTags.
  ///
  /// In en, this message translates to:
  /// **'Total Tags: {count}'**
  String totalTags(Object count);

  /// No description provided for @uniqueTags.
  ///
  /// In en, this message translates to:
  /// **'Unique Tags: {count}'**
  String uniqueTags(Object count);

  /// No description provided for @scanRate.
  ///
  /// In en, this message translates to:
  /// **'Scan Rate: {rate} tags/sec'**
  String scanRate(Object rate);

  /// No description provided for @noTagsFound.
  ///
  /// In en, this message translates to:
  /// **'No tags found'**
  String get noTagsFound;

  /// No description provided for @scanToFindTags.
  ///
  /// In en, this message translates to:
  /// **'Start scanning to find tags'**
  String get scanToFindTags;

  /// No description provided for @writeEPCTitle.
  ///
  /// In en, this message translates to:
  /// **'Write EPC'**
  String get writeEPCTitle;

  /// No description provided for @currentEPC.
  ///
  /// In en, this message translates to:
  /// **'Current EPC'**
  String get currentEPC;

  /// No description provided for @newEPC.
  ///
  /// In en, this message translates to:
  /// **'New EPC'**
  String get newEPC;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @writeSelected.
  ///
  /// In en, this message translates to:
  /// **'Write Selected'**
  String get writeSelected;

  /// No description provided for @writeAll.
  ///
  /// In en, this message translates to:
  /// **'Write All'**
  String get writeAll;

  /// No description provided for @importCSV.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get importCSV;

  /// No description provided for @exportCSVTemplate.
  ///
  /// In en, this message translates to:
  /// **'Export CSV Template'**
  String get exportCSVTemplate;

  /// No description provided for @enterNewEPC.
  ///
  /// In en, this message translates to:
  /// **'Enter new EPC'**
  String get enterNewEPC;

  /// No description provided for @importCsvFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to import CSV: {error}'**
  String importCsvFailed(Object error);

  /// No description provided for @csvImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully imported {count} rows from CSV'**
  String csvImportSuccess(Object count);

  /// No description provided for @csvExportTemplate.
  ///
  /// In en, this message translates to:
  /// **'CSV template exported: {path}'**
  String csvExportTemplate(Object path);

  /// No description provided for @writeInProgress.
  ///
  /// In en, this message translates to:
  /// **'Writing tags... {done}/{total}'**
  String writeInProgress(Object done, Object total);

  /// No description provided for @writingComplete.
  ///
  /// In en, this message translates to:
  /// **'Writing complete. Successful: {success}, Failed: {failed}'**
  String writingComplete(Object failed, Object success);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @regionSettings.
  ///
  /// In en, this message translates to:
  /// **'Region Settings'**
  String get regionSettings;

  /// No description provided for @selectRegion.
  ///
  /// In en, this message translates to:
  /// **'Select Region'**
  String get selectRegion;

  /// No description provided for @powerSettings.
  ///
  /// In en, this message translates to:
  /// **'Power Settings'**
  String get powerSettings;

  /// No description provided for @outputPower.
  ///
  /// In en, this message translates to:
  /// **'Output Power: {power}dBm'**
  String outputPower(Object power);

  /// No description provided for @protocolSettings.
  ///
  /// In en, this message translates to:
  /// **'Protocol Settings'**
  String get protocolSettings;

  /// No description provided for @sessionSetting.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get sessionSetting;

  /// No description provided for @inventoryTarget.
  ///
  /// In en, this message translates to:
  /// **'Inventory Target'**
  String get inventoryTarget;

  /// No description provided for @dynamic.
  ///
  /// In en, this message translates to:
  /// **'Dynamic (A→B)'**
  String get dynamic;

  /// No description provided for @static.
  ///
  /// In en, this message translates to:
  /// **'Static'**
  String get static;

  /// No description provided for @targetFlag.
  ///
  /// In en, this message translates to:
  /// **'Target Flag'**
  String get targetFlag;

  /// No description provided for @inventoryMode.
  ///
  /// In en, this message translates to:
  /// **'Inventory Mode'**
  String get inventoryMode;

  /// No description provided for @powerSaving.
  ///
  /// In en, this message translates to:
  /// **'Power Saving'**
  String get powerSaving;

  /// No description provided for @fastMode.
  ///
  /// In en, this message translates to:
  /// **'Fast Mode'**
  String get fastMode;

  /// No description provided for @includeTID.
  ///
  /// In en, this message translates to:
  /// **'Include TID in inventory'**
  String get includeTID;

  /// No description provided for @soundSettings.
  ///
  /// In en, this message translates to:
  /// **'Sound Settings'**
  String get soundSettings;

  /// No description provided for @enableSound.
  ///
  /// In en, this message translates to:
  /// **'Enable Sound'**
  String get enableSound;

  /// No description provided for @testSound.
  ///
  /// In en, this message translates to:
  /// **'Test Sound'**
  String get testSound;

  /// No description provided for @rfLinkSettings.
  ///
  /// In en, this message translates to:
  /// **'RF Link Settings'**
  String get rfLinkSettings;

  /// No description provided for @rfLinkMode.
  ///
  /// In en, this message translates to:
  /// **'RF Link Mode'**
  String get rfLinkMode;

  /// No description provided for @rfLinkMode0.
  ///
  /// In en, this message translates to:
  /// **'Mode 0 (FM0)'**
  String get rfLinkMode0;

  /// No description provided for @rfLinkMode1.
  ///
  /// In en, this message translates to:
  /// **'Mode 1 (Miller 2)'**
  String get rfLinkMode1;

  /// No description provided for @rfLinkMode2.
  ///
  /// In en, this message translates to:
  /// **'Mode 2 (Miller 4)'**
  String get rfLinkMode2;

  /// No description provided for @rfLinkMode3.
  ///
  /// In en, this message translates to:
  /// **'Mode 3 (Miller 8)'**
  String get rfLinkMode3;

  /// No description provided for @frequencySettings.
  ///
  /// In en, this message translates to:
  /// **'Frequency Settings'**
  String get frequencySettings;

  /// No description provided for @frequencyPoint.
  ///
  /// In en, this message translates to:
  /// **'Frequency Point'**
  String get frequencyPoint;

  /// No description provided for @communicationSettings.
  ///
  /// In en, this message translates to:
  /// **'Communication Settings'**
  String get communicationSettings;

  /// No description provided for @baudRate.
  ///
  /// In en, this message translates to:
  /// **'Baud Rate'**
  String get baudRate;

  /// No description provided for @apiSettings.
  ///
  /// In en, this message translates to:
  /// **'API Settings'**
  String get apiSettings;

  /// No description provided for @actionEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Action Endpoint'**
  String get actionEndpoint;

  /// No description provided for @actionAPIKey.
  ///
  /// In en, this message translates to:
  /// **'Action API Key'**
  String get actionAPIKey;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @indonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get indonesian;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @resetToDefaults.
  ///
  /// In en, this message translates to:
  /// **'Reset to Defaults'**
  String get resetToDefaults;

  /// No description provided for @resetToDefaultsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset all settings to default values?'**
  String get resetToDefaultsConfirm;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @soundTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Sound Test'**
  String get soundTestTitle;

  /// No description provided for @playBeepSound.
  ///
  /// In en, this message translates to:
  /// **'Play Beep Sound'**
  String get playBeepSound;

  /// No description provided for @playSuccessSound.
  ///
  /// In en, this message translates to:
  /// **'Play Success Sound'**
  String get playSuccessSound;

  /// No description provided for @playErrorSound.
  ///
  /// In en, this message translates to:
  /// **'Play Error Sound'**
  String get playErrorSound;

  /// No description provided for @playAlertSound.
  ///
  /// In en, this message translates to:
  /// **'Play Alert Sound'**
  String get playAlertSound;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get unknownError;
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
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
