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

        // Settings Page
        'powerSetting': '{power} dBm',
        'applyPowerSetting': 'Terapkan Pengaturan Daya',
        'sessionMode': 'Mode {mode}',
        'baudRate': '{rate} bps',
        'session': 'Sesi',
        'dynamicAToB': 'Dinamis (A→B)',
        'staticTarget': 'Target Statis',
        'aToB': 'A→B',
        'bToA': 'B→A',
        'targetA': 'Target A',
        'targetB': 'Target B',
        'targetAtoB': 'A→B',
        'targetBtoA': 'B→A',
        'powerSaving': 'Hemat Daya',
        'fast': 'Cepat',
        'enableSounds': 'Aktifkan Suara',
        'testSounds': 'Uji Suara',
        'getReaderTemperature': 'Dapatkan Suhu Pembaca',
        'readerInformation': 'Informasi Pembaca',
        'soundTest': 'Uji Suara',
        'saveApiSettings': 'Simpan Pengaturan API',
        'readerTemperature': 'Suhu Pembaca',
        'error': 'Kesalahan',
        'enterValidUrl': 'Silakan masukkan URL yang valid',
        'apiSettingsSaved': 'Pengaturan API disimpan',
        'failedToSaveApiSettings': 'Gagal menyimpan pengaturan API',
        'powerSetTo': 'Daya disetel ke {power} dBm',

        // Sound Test Page
        'soundTestTitle': 'Uji Suara',
        'beep': 'Bunyi Bip',
        'success': 'Sukses',
        'beepSoundPlayed': 'Bunyi bip diputar',
        'successSoundPlayed': 'Bunyi sukses diputar',
        'errorSoundPlayed': 'Bunyi kesalahan diputar',

        // Inventory Page
        'confirmDeletion': 'Konfirmasi Penghapusan',
        'undoNotImplemented': 'Fungsi pembatalan belum diimplementasikan',
        'memoryBank': 'Bank Memori:',
        'reserved': 'Cadangan',
        'epc': 'EPC',
        'tid': 'TID',
        'user': 'Pengguna',
        'addressWord': 'Alamat (kata):',
        'wordCountAuto': 'Jumlah Kata (Otomatis-dihitung):',
        'passwordHex': 'Kata Sandi (Hex):',
        'dataCannotBeEmpty': 'Data tidak boleh kosong',
        'failedToExportTags': 'Gagal mengekspor tag',
        'errorExportingTags': 'Kesalahan mengekspor tag: {error}',
        'confirmWriteOperation': 'Konfirmasi Operasi Tulis',
        'proceed': 'Lanjutkan',
        'lockTag': 'Kunci Tag',
        'killTag': 'Matikan Tag',
        'exportToCsv': 'Ekspor ke CSV',
        'exportToExcel': 'Ekspor ke Excel',
        'tagCount': 'Tag: {count}',
        'scanning': 'Memindai',
        'idle': 'Siaga',
        'deviceName': 'Pembaca EL-UHF-RH03',
        'connectedViaUsb': 'Terhubung melalui USB',
        'firmware': 'Firmware: v1.0.0',
        'scanningForTags': 'Memindai tag...',
        'noTagsFound': 'Tidak ada tag ditemukan',
        'bringTagsCloser': 'Dekatkan tag RFID ke pembaca',
        'pressStartToBegin': 'Tekan tombol mulai untuk memulai',
        'removeTag': 'Hapus tag dengan EPC: {epc}?',
        'failedGetTemperature': 'Gagal mendapatkan suhu: {error}',
        'close': 'Tutup',
        'refresh': 'Segarkan',
        'failedGetReaderInfo': 'Gagal mendapatkan informasi pembaca: {error}',

        // Write EPC Page
        'writing': 'Menulis...',
        'rawCsvLines': 'Baris CSV mentah: {count}',
        'parsedCsvRows': 'Baris CSV diurai: {count}',
        'csvNeedsHeaderAndRow':
            'CSV memerlukan setidaknya header dan satu baris data',
        'totalEpcsFound': 'Total EPC ditemukan: {count}',
        'writingTagProgress': 'Menulis tag {current} dari {total}...',
        'errorImportingCsv': 'Kesalahan mengimpor CSV: {error}',
        'csvExportedSuccessfully': 'CSV diekspor dengan sukses',
        'errorExportingCsv': 'Kesalahan mengekspor CSV: {error}',
        'errorCreatingSampleCsv': 'Kesalahan membuat contoh CSV: {error}',
        'sampleCsvCreated':
            'Templat CSV contoh dibuat. Gunakan format ini untuk mengimpor EPC baru.',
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

        // Settings Page
        'powerSetting': '{power} dBm',
        'applyPowerSetting': 'Apply Power Setting',
        'sessionMode': 'Mode {mode}',
        'baudRate': '{rate} bps',
        'session': 'Session',
        'dynamicAToB': 'Dynamic (A→B)',
        'staticTarget': 'Static Target',
        'aToB': 'A→B',
        'bToA': 'B→A',
        'targetA': 'Target A',
        'targetB': 'Target B',
        'targetAtoB': 'A→B',
        'targetBtoA': 'B→A',
        'powerSaving': 'Power Saving',
        'fast': 'Fast',
        'enableSounds': 'Enable Sounds',
        'testSounds': 'Test Sounds',
        'getReaderTemperature': 'Get Reader Temperature',
        'readerInformation': 'Reader Information',
        'soundTest': 'Sound Test',
        'saveApiSettings': 'Save API Settings',
        'readerTemperature': 'Reader Temperature',
        'error': 'Error',
        'enterValidUrl': 'Please enter a valid URL',
        'apiSettingsSaved': 'API settings saved',
        'failedToSaveApiSettings': 'Failed to save API settings',
        'powerSetTo': 'Power set to {power} dBm',

        // Sound Test Page
        'soundTestTitle': 'Sound Test',
        'beep': 'Beep',
        'success': 'Success',
        'beepSoundPlayed': 'Beep sound played',
        'successSoundPlayed': 'Success sound played',
        'errorSoundPlayed': 'Error sound played',

        // Inventory Page
        'confirmDeletion': 'Confirm Deletion',
        'undoNotImplemented': 'Undo functionality not implemented',
        'memoryBank': 'Memory Bank:',
        'reserved': 'Reserved',
        'epc': 'EPC',
        'tid': 'TID',
        'user': 'User',
        'addressWord': 'Address (word):',
        'wordCountAuto': 'Word Count (Auto-calculated):',
        'passwordHex': 'Password (Hex):',
        'dataCannotBeEmpty': 'Data cannot be empty',
        'failedToExportTags': 'Failed to export tags',
        'errorExportingTags': 'Error exporting tags: {error}',
        'confirmWriteOperation': 'Confirm Write Operation',
        'proceed': 'Proceed',
        'lockTag': 'Lock Tag',
        'killTag': 'Kill Tag',
        'exportToCsv': 'Export to CSV',
        'exportToExcel': 'Export to Excel',
        'tagCount': 'Tags: {count}',
        'scanning': 'Scanning',
        'idle': 'Idle',
        'deviceName': 'EL-UHF-RH03 Reader',
        'connectedViaUsb': 'Connected via USB',
        'firmware': 'Firmware: v1.0.0',
        'scanningForTags': 'Scanning for tags...',
        'noTagsFound': 'No tags found',
        'bringTagsCloser': 'Bring RFID tags closer to the reader',
        'pressStartToBegin': 'Press the scan button to begin',
        'removeTag': 'Remove tag with EPC: {epc}?',
        'failedGetTemperature': 'Failed to get temperature: {error}',
        'close': 'Close',
        'refresh': 'Refresh',
        'failedGetReaderInfo': 'Failed to get reader information: {error}',

        // Write EPC Page
        'writing': 'Writing...',
        'rawCsvLines': 'Raw CSV lines: {count}',
        'parsedCsvRows': 'Parsed CSV rows: {count}',
        'csvNeedsHeaderAndRow': 'CSV needs at least a header and one data row',
        'totalEpcsFound': 'Total EPCs found: {count}',
        'writingTagProgress': 'Writing tag {current} of {total}...',
        'errorImportingCsv': 'Error importing CSV: {error}',
        'csvExportedSuccessfully': 'CSV exported successfully',
        'errorExportingCsv': 'Error exporting CSV: {error}',
        'errorCreatingSampleCsv': 'Error creating sample CSV: {error}',
        'sampleCsvCreated':
            'Sample CSV template created. Use this format to import new EPCs.',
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
