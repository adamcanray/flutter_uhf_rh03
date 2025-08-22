import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/settings_storage_service.dart';
import '../reader_cubit/reader_cubit.dart';

// This file contains the implementation of persistence-related methods for the ReaderCubit
// We need these to be actual methods of the class (not extensions) to access emit() properly

extension ReaderCubitPersistenceImpl on ReaderCubit {
  /// Save current device settings to storage
  Future<void> saveSettingsToStorage() async {
    try {
      final storageService = await SettingsStorageService.getInstance();

      // Get current frequency region - use 0 as fallback
      final frequencyRegion = await getFrequencyRegion() ?? 0;

      // Get current EPC/TID/User mode - use 0 as fallback
      final epcTidUserMode = await getEpcTidUserMode() ?? 0;

      // Save all settings
      await storageService.saveDeviceSettings(
        power: power,
        frequencyRegion: frequencyRegion,
        isMoreTagsEnabled: isMoreTag,
        epcTidUserMode: epcTidUserMode,
        baudRate: 115200, // Fixed baudrate for now
      );

      log('ReaderCubit >> Saved settings to storage');
    } catch (e) {
      log('ReaderCubit >> Error saving settings to storage: $e');
    }
  }

  /// Apply saved settings to the device
  /// Use this when connecting to ensure device has our saved settings
  Future<void> applySettingsToDevice() async {
    try {
      if (!isConnected) {
        log('ReaderCubit >> Cannot apply settings, device not connected');
        return;
      }

      final storageService = await SettingsStorageService.getInstance();
      final deviceSettings = await storageService.loadDeviceSettings();

      // Apply power setting
      final powerSuccess = await setPower(deviceSettings['power']);

      // Apply frequency region
      final regionSuccess = await setFrequencyRegion(
        deviceSettings['frequencyRegion'],
      );

      // Apply EPC/TID/User mode
      final modeSuccess = await setEpcTidUserMode(
        deviceSettings['epcTidUserMode'],
      );

      log(
        'ReaderCubit >> Applied settings to device - Power: $powerSuccess, Region: $regionSuccess, Mode: $modeSuccess',
      );
    } catch (e) {
      log('ReaderCubit >> Error applying settings to device: $e');
    }
  }
}
