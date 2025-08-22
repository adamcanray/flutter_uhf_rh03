import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for persisting application settings to local storage
class SettingsStorageService {
  static const String _apiSettingsKey = 'rfid_api_settings';
  static const String _deviceSettingsKey = 'rfid_device_settings';
  static const String _uiSettingsKey = 'rfid_ui_settings';

  // Singleton instance
  static SettingsStorageService? _instance;

  final SharedPreferences _prefs;

  // Private constructor
  SettingsStorageService._internal(this._prefs);

  /// Factory constructor to get the instance
  static Future<SettingsStorageService> getInstance() async {
    if (_instance == null) {
      final prefs = await SharedPreferences.getInstance();
      _instance = SettingsStorageService._internal(prefs);
    }
    return _instance!;
  }

  /// Saves API settings to shared preferences
  Future<bool> saveApiSettings({
    required String actionEndpoint,
    required String actionKey,
  }) async {
    try {
      final Map<String, dynamic> settings = {
        'actionEndpoint': actionEndpoint,
        'actionKey': actionKey,
      };

      final jsonString = jsonEncode(settings);
      return await _prefs.setString(_apiSettingsKey, jsonString);
    } catch (e) {
      debugPrint('Error saving API settings: $e');
      return false;
    }
  }

  /// Loads API settings from shared preferences
  Future<Map<String, String>> loadApiSettings() async {
    try {
      final jsonString = _prefs.getString(_apiSettingsKey);
      if (jsonString == null || jsonString.isEmpty) {
        return {'actionEndpoint': '', 'actionKey': ''};
      }

      final Map<String, dynamic> settings = jsonDecode(jsonString);
      return {
        'actionEndpoint': settings['actionEndpoint'] ?? '',
        'actionKey': settings['actionKey'] ?? '',
      };
    } catch (e) {
      debugPrint('Error loading API settings: $e');
      return {'actionEndpoint': '', 'actionKey': ''};
    }
  }

  /// Saves device settings to shared preferences
  ///
  /// This caches the device settings, but live data from the device
  /// should always take precedence when available
  Future<bool> saveDeviceSettings({
    required int power,
    required int frequencyRegion,
    required bool isMoreTagsEnabled,
    required int epcTidUserMode,
    required int baudRate,
  }) async {
    try {
      final Map<String, dynamic> settings = {
        'power': power,
        'frequencyRegion': frequencyRegion,
        'isMoreTagsEnabled': isMoreTagsEnabled,
        'epcTidUserMode': epcTidUserMode,
        'baudRate': baudRate,
        'lastUpdated': DateTime.now().millisecondsSinceEpoch,
      };

      final jsonString = jsonEncode(settings);
      return await _prefs.setString(_deviceSettingsKey, jsonString);
    } catch (e) {
      debugPrint('Error saving device settings: $e');
      return false;
    }
  }

  /// Loads device settings from shared preferences
  ///
  /// These values should be used as fallbacks when device data
  /// is not available or during initialization
  Future<Map<String, dynamic>> loadDeviceSettings() async {
    try {
      final jsonString = _prefs.getString(_deviceSettingsKey);
      if (jsonString == null || jsonString.isEmpty) {
        return {
          'power': 5,
          'frequencyRegion': 0, // USA
          'isMoreTagsEnabled': false,
          'epcTidUserMode': 0,
          'baudRate': 115200,
          'lastUpdated': 0,
        };
      }

      final Map<String, dynamic> settings = jsonDecode(jsonString);
      return {
        'power': settings['power'] ?? 5,
        'frequencyRegion': settings['frequencyRegion'] ?? 0,
        'isMoreTagsEnabled': settings['isMoreTagsEnabled'] ?? false,
        'epcTidUserMode': settings['epcTidUserMode'] ?? 0,
        'baudRate': settings['baudRate'] ?? 115200,
        'lastUpdated': settings['lastUpdated'] ?? 0,
      };
    } catch (e) {
      debugPrint('Error loading device settings: $e');
      return {
        'power': 5,
        'frequencyRegion': 0,
        'isMoreTagsEnabled': false,
        'epcTidUserMode': 0,
        'baudRate': 115200,
        'lastUpdated': 0,
      };
    }
  }

  /// Saves UI settings to shared preferences
  Future<bool> saveUiSettings({
    required bool isSoundEnabled,
    required bool isVibrationEnabled,
    required bool isDarkMode,
  }) async {
    try {
      final Map<String, dynamic> settings = {
        'isSoundEnabled': isSoundEnabled,
        'isVibrationEnabled': isVibrationEnabled,
        'isDarkMode': isDarkMode,
      };

      final jsonString = jsonEncode(settings);
      return await _prefs.setString(_uiSettingsKey, jsonString);
    } catch (e) {
      debugPrint('Error saving UI settings: $e');
      return false;
    }
  }

  /// Loads UI settings from shared preferences
  Future<Map<String, bool>> loadUiSettings() async {
    try {
      final jsonString = _prefs.getString(_uiSettingsKey);
      if (jsonString == null || jsonString.isEmpty) {
        return {
          'isSoundEnabled': true,
          'isVibrationEnabled': true,
          'isDarkMode': false,
        };
      }

      final Map<String, dynamic> settings = jsonDecode(jsonString);
      return {
        'isSoundEnabled': settings['isSoundEnabled'] ?? true,
        'isVibrationEnabled': settings['isVibrationEnabled'] ?? true,
        'isDarkMode': settings['isDarkMode'] ?? false,
      };
    } catch (e) {
      debugPrint('Error loading UI settings: $e');
      return {
        'isSoundEnabled': true,
        'isVibrationEnabled': true,
        'isDarkMode': false,
      };
    }
  }

  /// Clears all settings
  Future<bool> clearAllSettings() async {
    try {
      await _prefs.remove(_apiSettingsKey);
      await _prefs.remove(_deviceSettingsKey);
      await _prefs.remove(_uiSettingsKey);
      return true;
    } catch (e) {
      debugPrint('Error clearing settings: $e');
      return false;
    }
  }
}
