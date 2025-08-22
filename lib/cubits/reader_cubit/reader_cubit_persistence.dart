// Extension for ReaderCubit to add persistence capabilities
import 'dart:developer';
import '../../services/settings_storage_service.dart';
import '../reader_cubit/reader_cubit.dart';

// We can't use extension methods to call emit or access private fields directly
// Instead, we'll add regular methods to the ReaderCubit class
extension ReaderCubitPersistenceExt on ReaderCubit {
  /// Allows initializing the Cubit from saved settings
  Future<void> initializeFromStorage() async {
    try {
      final storageService = await SettingsStorageService.getInstance();
      final deviceSettings = await storageService.loadDeviceSettings();

      // Update the properties through the setters
      power = deviceSettings['power'];

      // Use the setter method we added
      setIsMoreTag(deviceSettings['isMoreTagsEnabled']);

      // Create the settings state
      final settingsState = ReaderLoadedSettingsState(
        power: power,
        isMoreTag: isMoreTag,
        frequencyRegion: deviceSettings['frequencyRegion'],
        epcTidUserMode: deviceSettings['epcTidUserMode'],
        baudRate: deviceSettings['baudRate'],
      );

      // Use the non-nullable version since we're providing a state
      emitSettingsState(settingsState);

      // Log successful initialization
      log(
        'ReaderCubit >> Initialized from storage with settings: $deviceSettings',
      );
    } catch (e) {
      log('ReaderCubit >> Error initializing from storage: $e');
    }
  }
}
