import 'package:flutter/material.dart';
// We'll uncomment this import once the generation is successful and the file exists
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// This extension provides translation utilities
extension BuildContextExt on BuildContext {
  // Temporary translation implementation until the generated files are available
  String translate(String key, {Map<String, String>? args}) {
    // Basic translation dictionary
    const Map<String, Map<String, String>> translations = {
      'id': {
        'appTitle': 'EL-UHF-RH03 Reader',
        'exportTags': 'Ekspor tag',
        'bulkWriteEPCs': 'Tulis EPC Massal',
        'readerSettings': 'Pengaturan Pembaca',
        'stopScanningBeforeAccessing':
            'Harap hentikan pemindaian sebelum mengakses {feature}',
        'start': 'Mulai',
        'stop': 'Berhenti',
        'clear': 'Hapus',
        'clearAll': 'Hapus Semua',
        'export': 'Ekspor',
        'cancel': 'Batal',
        'save': 'Simpan',
        'delete': 'Hapus',
        'settings': 'Pengaturan',
        'language': 'Bahasa',
        'settingsTitle': 'Pengaturan',
        'languageSettings': 'Pengaturan Bahasa',
        'selectLanguage': 'Pilih Bahasa',
        'indonesian': 'Bahasa Indonesia',
        'english': 'English',
        'startScan': 'Mulai',
        'stopScan': 'Hentikan',
        'actions': 'Aksi',
        'currentEPC': 'EPC Saat Ini',
        'newEPC': 'EPC Baru',
        'bulkWrite': 'Tulis Massal',
        'selectActionFor': 'Pilih aksi untuk {count} tag:',
        'saveSettingsTip':
            'Tip: Anda dapat menyimpan pengaturan ini di halaman Pengaturan untuk penggunaan selanjutnya.',
        'noEndpointSettings':
            'Pengaturan Endpoint Aksi tidak ditemukan. Silakan masukkan API endpoint dan kunci di bawah ini:',
        'sendTagsAsAction':
            'Kirim {count} tag sebagai {action} ke sistem gudang?',
        'retryFailed': 'Coba Lagi yang Gagal',
        'noFailedTags': 'Tidak ada tag yang gagal untuk dicoba lagi',
      },
      'en': {
        'appTitle': 'EL-UHF-RH03 Reader',
        'exportTags': 'Export tags',
        'bulkWriteEPCs': 'Bulk Write EPCs',
        'readerSettings': 'Reader settings',
        'stopScanningBeforeAccessing':
            'Please stop scanning before accessing {feature}',
        'start': 'Start',
        'stop': 'Stop',
        'clear': 'Clear',
        'clearAll': 'Clear All',
        'export': 'Export',
        'cancel': 'Cancel',
        'save': 'Save',
        'delete': 'Delete',
        'settings': 'Settings',
        'language': 'Language',
        'settingsTitle': 'Settings',
        'languageSettings': 'Language Settings',
        'selectLanguage': 'Select Language',
        'indonesian': 'Bahasa Indonesia',
        'english': 'English',
        'startScan': 'Start',
        'stopScan': 'Stop',
        'actions': 'Actions',
        'currentEPC': 'Current EPC',
        'newEPC': 'New EPC',
        'bulkWrite': 'Bulk Write',
        'selectActionFor': 'Select an action for {count} tags:',
        'saveSettingsTip':
            'Tip: You can save these settings in the Settings page for future use.',
        'noEndpointSettings':
            'No Action Endpoint Settings found. Please enter the API endpoint and key below:',
        'sendTagsAsAction':
            'Send {count} tags as {action} to warehouse system?',
        'retryFailed': 'Retry Failed',
        'noFailedTags': 'No failed tags to retry',
      },
    };

    // Get current locale or default to Indonesian
    final locale = Localizations.localeOf(this).languageCode;
    final localMap = translations[locale] ?? translations['id']!;

    // Get translation or fall back to key
    String translation = localMap[key] ?? key;

    // Replace placeholders if args are provided
    if (args != null) {
      args.forEach((argKey, argValue) {
        translation = translation.replaceAll('{$argKey}', argValue);
      });
    }

    return translation;
  }

  // Once the generated files are available, we'll update this to:
  // AppLocalizations get l10n => AppLocalizations.of(this)!;
}
