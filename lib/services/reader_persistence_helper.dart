// Helper class for managing persistence between ReaderCubit and UI
import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/settings_storage_service.dart';
import '../cubits/reader_cubit/reader_cubit.dart';

/// Helper class to bridge between SettingsPage and ReaderCubit
/// This avoids needing to modify ReaderCubit class directly
class ReaderPersistenceHelper {
  // Method to load settings and apply to ReaderCubit
  static Future<void> loadSettingsToReader(ReaderCubit cubit) async {
    try {
      final service = await SettingsStorageService.getInstance();
      final settings = await service.loadDeviceSettings();

      // Only update reader properties, don't try to emit state
      cubit.power = settings['power'];

      // Just a workaround until proper implementation
      log('Loaded settings from storage: $settings');
    } catch (e) {
      log('Error loading settings to reader: $e');
    }
  }

  // Method to save current reader settings
  static Future<void> saveReaderSettings(ReaderCubit cubit) async {
    try {
      final service = await SettingsStorageService.getInstance();

      // Get values from reader
      await service.saveDeviceSettings(
        power: cubit.power,
        frequencyRegion: 0, // Default
        isMoreTagsEnabled: cubit.isMoreTag,
        epcTidUserMode: 0, // Default
        baudRate: 115200, // Default
      );

      log('Saved reader settings to storage');
    } catch (e) {
      log('Error saving reader settings: $e');
    }
  }

  // Method to get API settings directly for UI
  static Future<Map<String, String>> getApiSettings() async {
    try {
      final service = await SettingsStorageService.getInstance();
      return await service.loadApiSettings();
    } catch (e) {
      log('Error getting API settings: $e');
      return {'actionEndpoint': '', 'actionKey': ''};
    }
  }

  // Method to save API settings from UI
  static Future<bool> saveApiSettings({
    required String actionEndpoint,
    required String actionKey,
  }) async {
    try {
      final service = await SettingsStorageService.getInstance();
      return await service.saveApiSettings(
        actionEndpoint: actionEndpoint,
        actionKey: actionKey,
      );
    } catch (e) {
      log('Error saving API settings: $e');
      return false;
    }
  }

  // Method to get device settings for UI initialization
  static Future<Map<String, dynamic>> getDeviceSettings() async {
    try {
      final service = await SettingsStorageService.getInstance();
      return await service.loadDeviceSettings();
    } catch (e) {
      log('Error getting device settings: $e');
      return {
        'power': 5,
        'frequencyRegion': 0,
        'isMoreTagsEnabled': false,
        'epcTidUserMode': 0,
        'baudRate': 115200,
      };
    }
  }
}
