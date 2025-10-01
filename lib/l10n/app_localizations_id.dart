// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'EL-UHF-RH03 Reader';

  @override
  String get exportTags => 'Ekspor tag';

  @override
  String get bulkWriteEPCs => 'Tulis EPC Massal';

  @override
  String get readerSettings => 'Pengaturan Pembaca';

  @override
  String stopScanningBeforeAccessing(Object feature) {
    return 'Harap hentikan pemindaian sebelum mengakses $feature';
  }

  @override
  String get start => 'Mulai';

  @override
  String get stop => 'Berhenti';

  @override
  String get clear => 'Hapus';

  @override
  String get clearAll => 'Hapus Semua';

  @override
  String get export => 'Ekspor';

  @override
  String get cancel => 'Batal';

  @override
  String get save => 'Simpan';

  @override
  String get delete => 'Hapus';

  @override
  String get upload => 'Upload';

  @override
  String get download => 'Download';

  @override
  String get print => 'Print';

  @override
  String get exportTagsTitle => 'Ekspor Tag';

  @override
  String get exportTagsDescription => 'Pilih format untuk ekspor data tag:';

  @override
  String get exportAsCSV => 'Ekspor sebagai CSV';

  @override
  String get exportAsJSON => 'Ekspor sebagai JSON';

  @override
  String get exportingTags => 'Mengekspor tag...';

  @override
  String exportSuccess(Object path) {
    return 'Ekspor berhasil: $path';
  }

  @override
  String exportFailed(Object error) {
    return 'Ekspor gagal: $error';
  }

  @override
  String get openFile => 'Buka File';

  @override
  String scanningStatus(Object status) {
    return 'Status Pemindaian: $status';
  }

  @override
  String get scanningActive => 'Aktif';

  @override
  String get scanningStopped => 'Berhenti';

  @override
  String totalTags(Object count) {
    return 'Total Tag: $count';
  }

  @override
  String uniqueTags(Object count) {
    return 'Tag Unik: $count';
  }

  @override
  String scanRate(Object rate) {
    return 'Kecepatan Scan: $rate tag/detik';
  }

  @override
  String get noTagsFound => 'Tidak ada tag ditemukan';

  @override
  String get scanToFindTags => 'Mulai pemindaian untuk menemukan tag';

  @override
  String get writeEPCTitle => 'Tulis EPC';

  @override
  String get currentEPC => 'EPC Saat Ini';

  @override
  String get newEPC => 'EPC Baru';

  @override
  String get status => 'Status';

  @override
  String get pending => 'Tertunda';

  @override
  String get success => 'Berhasil';

  @override
  String get failed => 'Gagal';

  @override
  String get writeSelected => 'Tulis yang Dipilih';

  @override
  String get writeAll => 'Tulis Semua';

  @override
  String get importCSV => 'Impor CSV';

  @override
  String get exportCSVTemplate => 'Ekspor Template CSV';

  @override
  String get enterNewEPC => 'Masukkan EPC baru';

  @override
  String importCsvFailed(Object error) {
    return 'Gagal mengimpor CSV: $error';
  }

  @override
  String csvImportSuccess(Object count) {
    return 'Berhasil mengimpor $count baris dari CSV';
  }

  @override
  String csvExportTemplate(Object path) {
    return 'Template CSV diekspor: $path';
  }

  @override
  String writeInProgress(Object done, Object total) {
    return 'Menulis tag... $done/$total';
  }

  @override
  String writingComplete(Object failed, Object success) {
    return 'Penulisan selesai. Berhasil: $success, Gagal: $failed';
  }

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get regionSettings => 'Pengaturan Wilayah';

  @override
  String get selectRegion => 'Pilih Wilayah';

  @override
  String get powerSettings => 'Pengaturan Daya';

  @override
  String outputPower(Object power) {
    return 'Daya Output: ${power}dBm';
  }

  @override
  String get protocolSettings => 'Pengaturan Protokol';

  @override
  String get sessionSetting => 'Sesi';

  @override
  String get inventoryTarget => 'Target Inventaris';

  @override
  String get dynamic => 'Dinamis (A→B)';

  @override
  String get static => 'Statis';

  @override
  String get targetFlag => 'Bendera Target';

  @override
  String get inventoryMode => 'Mode Inventaris';

  @override
  String get powerSaving => 'Hemat Daya';

  @override
  String get fastMode => 'Mode Cepat';

  @override
  String get includeTID => 'Sertakan TID dalam inventaris';

  @override
  String get soundSettings => 'Pengaturan Suara';

  @override
  String get enableSound => 'Aktifkan Suara';

  @override
  String get testSound => 'Uji Suara';

  @override
  String get rfLinkSettings => 'Pengaturan Tautan RF';

  @override
  String get rfLinkMode => 'Mode Tautan RF';

  @override
  String get rfLinkMode0 => 'Mode 0 (FM0)';

  @override
  String get rfLinkMode1 => 'Mode 1 (Miller 2)';

  @override
  String get rfLinkMode2 => 'Mode 2 (Miller 4)';

  @override
  String get rfLinkMode3 => 'Mode 3 (Miller 8)';

  @override
  String get frequencySettings => 'Pengaturan Frekuensi';

  @override
  String get frequencyPoint => 'Titik Frekuensi';

  @override
  String get communicationSettings => 'Pengaturan Komunikasi';

  @override
  String get baudRate => 'Baud Rate';

  @override
  String get apiSettings => 'Pengaturan API';

  @override
  String get actionEndpoint => 'Endpoint Aksi';

  @override
  String get actionAPIKey => 'Kunci API Aksi';

  @override
  String get language => 'Bahasa';

  @override
  String get selectLanguage => 'Pilih Bahasa';

  @override
  String get indonesian => 'Bahasa Indonesia';

  @override
  String get english => 'English';

  @override
  String get resetToDefaults => 'Kembali ke Pengaturan Awal';

  @override
  String get resetToDefaultsConfirm =>
      'Apakah Anda yakin ingin mengatur ulang semua pengaturan ke nilai default?';

  @override
  String get yes => 'Ya';

  @override
  String get no => 'Tidak';

  @override
  String get settingsSaved => 'Pengaturan disimpan';

  @override
  String get soundTestTitle => 'Uji Suara';

  @override
  String get playBeepSound => 'Putar Suara Beep';

  @override
  String get playSuccessSound => 'Putar Suara Sukses';

  @override
  String get playErrorSound => 'Putar Suara Error';

  @override
  String get playAlertSound => 'Putar Suara Peringatan';

  @override
  String get unknownError => 'Kesalahan tidak diketahui';
}
