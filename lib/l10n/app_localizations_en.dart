// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'EL-UHF-RH03 Reader';

  @override
  String get exportTags => 'Export tags';

  @override
  String get bulkWriteEPCs => 'Bulk Write EPCs';

  @override
  String get readerSettings => 'Reader settings';

  @override
  String stopScanningBeforeAccessing(Object feature) {
    return 'Please stop scanning before accessing $feature';
  }

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get clear => 'Clear';

  @override
  String get clearAll => 'Clear All';

  @override
  String get export => 'Export';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get upload => 'Upload';

  @override
  String get download => 'Download';

  @override
  String get print => 'Print';

  @override
  String get exportTagsTitle => 'Export Tags';

  @override
  String get exportTagsDescription => 'Select format for tag data export:';

  @override
  String get exportAsCSV => 'Export as CSV';

  @override
  String get exportAsJSON => 'Export as JSON';

  @override
  String get exportingTags => 'Exporting tags...';

  @override
  String exportSuccess(Object path) {
    return 'Export successful: $path';
  }

  @override
  String exportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get openFile => 'Open File';

  @override
  String scanningStatus(Object status) {
    return 'Scanning Status: $status';
  }

  @override
  String get scanningActive => 'Active';

  @override
  String get scanningStopped => 'Stopped';

  @override
  String totalTags(Object count) {
    return 'Total Tags: $count';
  }

  @override
  String uniqueTags(Object count) {
    return 'Unique Tags: $count';
  }

  @override
  String scanRate(Object rate) {
    return 'Scan Rate: $rate tags/sec';
  }

  @override
  String get noTagsFound => 'No tags found';

  @override
  String get scanToFindTags => 'Start scanning to find tags';

  @override
  String get writeEPCTitle => 'Write EPC';

  @override
  String get currentEPC => 'Current EPC';

  @override
  String get newEPC => 'New EPC';

  @override
  String get status => 'Status';

  @override
  String get pending => 'Pending';

  @override
  String get success => 'Success';

  @override
  String get failed => 'Failed';

  @override
  String get writeSelected => 'Write Selected';

  @override
  String get writeAll => 'Write All';

  @override
  String get importCSV => 'Import CSV';

  @override
  String get exportCSVTemplate => 'Export CSV Template';

  @override
  String get enterNewEPC => 'Enter new EPC';

  @override
  String importCsvFailed(Object error) {
    return 'Failed to import CSV: $error';
  }

  @override
  String csvImportSuccess(Object count) {
    return 'Successfully imported $count rows from CSV';
  }

  @override
  String csvExportTemplate(Object path) {
    return 'CSV template exported: $path';
  }

  @override
  String writeInProgress(Object done, Object total) {
    return 'Writing tags... $done/$total';
  }

  @override
  String writingComplete(Object failed, Object success) {
    return 'Writing complete. Successful: $success, Failed: $failed';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get regionSettings => 'Region Settings';

  @override
  String get selectRegion => 'Select Region';

  @override
  String get powerSettings => 'Power Settings';

  @override
  String outputPower(Object power) {
    return 'Output Power: ${power}dBm';
  }

  @override
  String get protocolSettings => 'Protocol Settings';

  @override
  String get sessionSetting => 'Session';

  @override
  String get inventoryTarget => 'Inventory Target';

  @override
  String get dynamic => 'Dynamic (A→B)';

  @override
  String get static => 'Static';

  @override
  String get targetFlag => 'Target Flag';

  @override
  String get inventoryMode => 'Inventory Mode';

  @override
  String get powerSaving => 'Power Saving';

  @override
  String get fastMode => 'Fast Mode';

  @override
  String get includeTID => 'Include TID in inventory';

  @override
  String get soundSettings => 'Sound Settings';

  @override
  String get enableSound => 'Enable Sound';

  @override
  String get testSound => 'Test Sound';

  @override
  String get rfLinkSettings => 'RF Link Settings';

  @override
  String get rfLinkMode => 'RF Link Mode';

  @override
  String get rfLinkMode0 => 'Mode 0 (FM0)';

  @override
  String get rfLinkMode1 => 'Mode 1 (Miller 2)';

  @override
  String get rfLinkMode2 => 'Mode 2 (Miller 4)';

  @override
  String get rfLinkMode3 => 'Mode 3 (Miller 8)';

  @override
  String get frequencySettings => 'Frequency Settings';

  @override
  String get frequencyPoint => 'Frequency Point';

  @override
  String get communicationSettings => 'Communication Settings';

  @override
  String get baudRate => 'Baud Rate';

  @override
  String get apiSettings => 'API Settings';

  @override
  String get actionEndpoint => 'Action Endpoint';

  @override
  String get actionAPIKey => 'Action API Key';

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get indonesian => 'Bahasa Indonesia';

  @override
  String get english => 'English';

  @override
  String get resetToDefaults => 'Reset to Defaults';

  @override
  String get resetToDefaultsConfirm =>
      'Are you sure you want to reset all settings to default values?';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get soundTestTitle => 'Sound Test';

  @override
  String get playBeepSound => 'Play Beep Sound';

  @override
  String get playSuccessSound => 'Play Success Sound';

  @override
  String get playErrorSound => 'Play Error Sound';

  @override
  String get playAlertSound => 'Play Alert Sound';

  @override
  String get unknownError => 'Unknown error';
}
