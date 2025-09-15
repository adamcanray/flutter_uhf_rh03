import 'dart:convert';
import 'dart:developer';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

/// A service to persist device settings to disk
/// Uses file storage for cross-platform compatibility
class SettingsStorageService {
  static SettingsStorageService? _instance;
  late final Directory _appDocDir;
  static const String _settingsFileName = 'device_settings.json';

  // Private constructor
  SettingsStorageService._();

  /// Gets the singleton instance of SettingsStorageService
  static Future<SettingsStorageService> getInstance() async {
    if (_instance == null) {
      _instance = SettingsStorageService._();
      await _instance!._init();
    }
    return _instance!;
  }

  // Initialize the service
  Future<void> _init() async {
    try {
      _appDocDir = await getApplicationDocumentsDirectory();
      log(
        'SettingsStorageService >> Initialized with path: ${_appDocDir.path}',
      );
    } catch (e) {
      log('SettingsStorageService >> Error initializing: $e');
      rethrow;
    }
  }

  /// Get the file where settings are stored
  File _getSettingsFile() {
    return File('${_appDocDir.path}/$_settingsFileName');
  }

  /// Load device settings from storage
  /// Returns a map of settings or default values if no settings found
  Future<Map<String, dynamic>> loadDeviceSettings() async {
    try {
      final file = _getSettingsFile();

      // Check if file exists
      if (!await file.exists()) {
        log(
          'SettingsStorageService >> Settings file not found, returning defaults',
        );
        return _getDefaultSettings();
      }

      // Read and parse the JSON file
      final String contents = await file.readAsString();
      final Map<String, dynamic> settings = json.decode(contents);
      log('SettingsStorageService >> Loaded settings: $settings');
      return settings;
    } catch (e) {
      log('SettingsStorageService >> Error loading settings: $e');
      return _getDefaultSettings();
    }
  }

  /// Save device settings to storage
  Future<bool> saveDeviceSettings(Map<String, dynamic> settings) async {
    try {
      final file = _getSettingsFile();
      final String jsonString = json.encode(settings);
      await file.writeAsString(jsonString);
      log('SettingsStorageService >> Saved settings: $settings');
      return true;
    } catch (e) {
      log('SettingsStorageService >> Error saving settings: $e');
      return false;
    }
  }

  /// Get default settings when no saved settings exist
  Map<String, dynamic> _getDefaultSettings() {
    return {
      'power': 25,
      'frequencyRegion': 0,
      'isMoreTagsEnabled': true,
      'epcTidUserMode': 0,
      'baudRate': 115200,
      'actionEndpoint': '',
      'actionKey': '',
      'rfLinkMode': 2,
      'frequencyPoint': 902750,
      'inventoryMode': 0,
      'session': 0,
      'inventoryTarget': 0,
      'targetFlag': 0,
      'inventoryTid': false,
    };
  }

  /// Clear all saved settings
  Future<bool> clearSettings() async {
    try {
      final file = _getSettingsFile();
      if (await file.exists()) {
        await file.delete();
        log('SettingsStorageService >> Settings cleared');
      }
      return true;
    } catch (e) {
      log('SettingsStorageService >> Error clearing settings: $e');
      return false;
    }
  }
}
