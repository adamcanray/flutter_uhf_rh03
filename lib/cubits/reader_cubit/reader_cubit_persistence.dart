// Extension for ReaderCubit to add persistence capabilities
import 'dart:developer';
import 'package:flutter_uhf_rh03/services/settings_storage_service.dart';
import '../reader_cubit/reader_cubit.dart';

// We can't use extension methods to call emit or access private fields directly
// This extension provides helper methods that don't directly call emit
extension ReaderCubitPersistenceExt on ReaderCubit {
  /// Allows initializing the Cubit from saved settings
  /// Note: This doesn't emit states directly as extensions can't use emit
  /// Call this from a method in ReaderCubit that can emit states
  Future<Map<String, dynamic>> loadSettingsFromStorage() async {
    try {
      final storageService = await SettingsStorageService.getInstance();
      final deviceSettings = await storageService.loadDeviceSettings();

      // Return the loaded settings so the caller can apply them
      log('ReaderCubit >> Loaded settings from storage: $deviceSettings');
      return deviceSettings;
    } catch (e) {
      log('ReaderCubit >> Error loading settings from storage: $e');
      // Return default settings on error
      return {
        'power': 25,
        'frequencyRegion': 0,
        'isMoreTagsEnabled': true,
        'epcTidUserMode': 0,
        'baudRate': 115200,
      };
    }
  }

  /// Apply settings to device without emitting states
  /// Call this from a method in ReaderCubit that can emit states
  Future<bool> applySettings(Map<String, dynamic> settings) async {
    try {
      // Update power property
      power = settings['power'];

      // Set more tag option via reader if possible
      try {
        bool isMoreTagsEnabled = settings['isMoreTagsEnabled'] ?? true;
        await reader.setIsMoreTag(isMoreTagsEnabled);
        log('ReaderCubit >> Applied isMoreTag setting: $isMoreTagsEnabled');
      } catch (e) {
        log('ReaderCubit >> Error setting isMoreTag: $e');
      }

      // Save settings to storage
      try {
        final storageService = await SettingsStorageService.getInstance();
        await storageService.saveDeviceSettings(settings);
        log('ReaderCubit >> Saved settings to storage');
      } catch (e) {
        log('ReaderCubit >> Error saving settings: $e');
        // Continue even if saving failed
      }

      log('ReaderCubit >> Successfully applied settings');
      return true;
    } catch (e) {
      log('ReaderCubit >> Error applying settings: $e');
      return false;
    }
  }
}
