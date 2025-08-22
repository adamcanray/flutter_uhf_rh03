import 'dart:developer';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/models.dart';
import '../../utils/sound_service.dart';
import '../../services/settings_storage_service.dart';
import '../../services/reader_rh03.dart';

part 'reader_state.dart';

class ReaderCubit extends Cubit<ReaderState> {
  ReaderCubit() : super(ReaderInitState());

  // EventChannel for inventory results
  late EventChannel inventoryEventChannel;

  // EventChannel for fire button events
  late EventChannel fireButtonEventChannel;

  // Variable for tracking fire button timing
  int _startTimeFireButton = DateTime.now().millisecondsSinceEpoch;

  // Reader instance
  final ReaderRH03 reader = ReaderRH03();

  // Tag storage
  List<Tag> tags = [];

  // Scanning state
  bool _isScanning = false;
  bool get isScanning => _isScanning;
  set isScanning(bool value) {
    _isScanning = value;
    emit(ReaderSetIsScanningState(isScanning: _isScanning));
  }

  // Power setting
  int _power = 25;
  int get power => _power;
  set power(int value) {
    _power = value;
  }

  // More tag optimization flag
  bool _isMoreTag =
      false; // Flag for optimization with large tag counts (>1000)
  bool get isMoreTag => _isMoreTag;
  set isMoreTag(bool value) {
    _isMoreTag = value;
  }

  // Connection state
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  // Reader version
  String _readerVersion = "Unknown";
  String get readerVersion => _readerVersion;

  // Initialize the cubit
  Future<void> init() async {
    log('ReaderCubit() >> init()');

    emit(ReaderLoadingInitState());

    // Set up event channels
    inventoryEventChannel = const EventChannel(
      'com.example.flutter_uhf_rh03/inventory_result',
    );

    // Listen for inventory events
    inventoryEventChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        if (event == null || event is! Map) {
          return;
        }

        final String epc = event['epc'] ?? '';
        final int rssi = event['rssi'] ?? 0;

        if (epc.isEmpty) {
          return;
        }

        final Tag tagTemp = Tag(epc, rssi, count: 1);
        bool isNewTag = !tags.map((e) => e.epc).toList().contains(tagTemp.epc);
        _addTag(tagTemp);

        // Play sound for new tags
        if (isNewTag) {
          SoundService.getInstance().playBeep();
        }

        emit(ReaderResponseInventoryState(tags: tags));
      },
      onError: (Object error) {
        log('ReaderCubit() >> inventoryEventChannel >> onError: $error');
      },
    );

    // Set up fire button event channel
    fireButtonEventChannel = const EventChannel(
      'com.example.flutter_uhf_rh03/fire_button',
    );

    // Listen for fire button events
    fireButtonEventChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        if (event == null || event is! Map) {
          return;
        }

        final bool keyDown = event['keyDown'] ?? false;
        if (keyDown) {
          // Store timestamp for key down
          _startTimeFireButton = DateTime.now().millisecondsSinceEpoch;

          // Start inventory if not already scanning
          if (!_isScanning) {
            toggleInventory();
          }
        } else {
          // Key up - check if it was a short press
          final int currentTime = DateTime.now().millisecondsSinceEpoch;
          final duration = currentTime - _startTimeFireButton;

          // If key was pressed less than 500ms, toggle inventory
          // Otherwise, key was held down, so do nothing on key up
          if (duration < 500) {
            toggleInventory();
          }
        }
      },
      onError: (Object error) {
        log('ReaderCubit() >> fireButtonEventChannel >> onError: $error');
      },
    );

    emit(ReaderDoneInitState());

    // Load settings from storage
    await initializeFromStorage();
  }

  // Add tag, if contains same EPC: count +1
  void _addTag(Tag paramTag) {
    bool containsEpc = tags.map((e) => e.epc).toList().contains(paramTag.epc);
    if (containsEpc) {
      int index = tags.indexWhere((element) => element.epc == paramTag.epc);
      Tag tag = tags.firstWhere((element) => element.epc == paramTag.epc);
      tags[index] = tag.copyWith(rssi: paramTag.rssi, count: tag.count + 1);
    } else {
      tags.add(paramTag);
    }
    tags.sort((a, b) => b.rssi.compareTo(a.rssi));
  }

  // Toggle inventory (start/stop)
  Future<void> toggleInventory() async {
    log('ReaderCubit() >> toggleInventory() >> current state: $_isScanning');

    if (!_isConnected) {
      try {
        bool connected = await ensureConnected();
        if (!connected) {
          // ensureConnected already emits an error state if connection fails
          return;
        }
      } catch (e) {
        emit(ReaderFailedState(message: 'Connection error: $e'));
        return;
      }
    }

    if (!_isScanning) {
      try {
        bool? result = await reader.startInventory();
        if (result != true) {
          emit(ReaderFailedState(message: 'Failed to start inventory'));
          return;
        }

        isScanning = true;
      } catch (e) {
        emit(ReaderFailedState(message: 'Error starting inventory: $e'));
      }
    } else {
      try {
        bool? result = await reader.stopInventory();
        if (result != true) {
          emit(ReaderFailedState(message: 'Failed to stop inventory'));
          return;
        }

        isScanning = false;
      } catch (e) {
        emit(ReaderFailedState(message: 'Error stopping inventory: $e'));
      }
    }
  }

  // Clear the tag list
  void clearTags() {
    tags = [];
    emit(ReaderResponseInventoryState(tags: tags));
  }

  // Connect to the reader
  Future<bool> connectReader() async {
    log('ReaderCubit() >> connectReader()');

    if (_isConnected) {
      log('ReaderCubit() >> connectReader() >> Already connected');
      return true;
    }

    emit(ReaderLoadingState(message: 'Connecting to reader...'));

    try {
      bool result = await reader.connect();
      if (!result) {
        log('ReaderCubit() >> connectReader() >> Connect returned false');
        // Don't emit state here to allow retries in ensureConnected
        return false;
      }

      // Set more tag optimization if needed
      if (_isMoreTag) {
        try {
          bool result = await reader.setIsMoreTag(_isMoreTag);
          if (!result) {
            log('ReaderCubit() >> connectReader() >> Failed to set isMoreTag');
          } else {
            log(
              'ReaderCubit() >> connectReader() >> Set isMoreTag=$_isMoreTag on reader',
            );
          }
        } catch (e) {
          log(
            'ReaderCubit() >> connectReader() >> Error setting isMoreTag: $e',
          );
        }
      }

      _isConnected = true;

      // Apply saved settings to device
      await applySettingsToDevice();

      // Emit ready state
      emit(ReaderReadyState());

      return true;
    } catch (e) {
      if (e is PlatformException) {
        emit(ReaderFailedState(message: 'Connection error: ${e.message}'));
      } else {
        emit(ReaderFailedState(message: 'Connection error: $e'));
      }
      return false;
    }
  }

  // Methods for handling settings
  Future<void> setIsMoreTag(bool value) async {
    log('ReaderCubit() >> setIsMoreTag() >> isMoreTag: $value');

    // Store the setting locally
    _isMoreTag = value;

    // Apply to device if connected or try to connect
    if (!_isConnected) {
      bool connected = await ensureConnected();
      if (!connected) {
        log('ReaderCubit() >> setIsMoreTag() >> Could not connect to reader');
        emitSettingsState(); // Still emit the state change with updated local value
        return;
      }
    }

    try {
      bool result = await reader.setIsMoreTag(value);
      log('ReaderCubit() >> setIsMoreTag() >> result: $result');
    } catch (e) {
      log('ReaderCubit() >> setIsMoreTag() >> Error: $e');
    }

    // Emit state change
    emitSettingsState();
  }

  // Method to emit settings state
  void emitSettingsState([ReaderLoadedSettingsState? state]) async {
    if (state != null) {
      emit(state);
      return;
    }

    // Create from current values
    int frequencyRegion = 0;
    int epcTidUserMode = 0;

    try {
      if (_isConnected) {
        frequencyRegion = await getFrequencyRegion() ?? 0;
        epcTidUserMode = await getEpcTidUserMode() ?? 0;
      }
    } catch (e) {
      log('ReaderCubit() >> emitSettingsState() >> Error getting values: $e');
    }

    emit(
      ReaderLoadedSettingsState(
        power: _power,
        isMoreTag: _isMoreTag,
        frequencyRegion: frequencyRegion,
        epcTidUserMode: epcTidUserMode,
        baudRate: 115200,
      ),
    );
  }

  // Methods to get settings from device
  Future<int?> getFrequencyRegion() async {
    try {
      if (!_isConnected) return null;
      return await reader.getFrequencyRegion();
    } catch (e) {
      log('ReaderCubit() >> getFrequencyRegion() >> Error: $e');
      return null;
    }
  }

  Future<int?> getEpcTidUserMode() async {
    try {
      if (!_isConnected) return null;
      return await reader.getEpcTidUserMode();
    } catch (e) {
      log('ReaderCubit() >> getEpcTidUserMode() >> Error: $e');
      return null;
    }
  }

  Future<int?> getBaudRate() async {
    try {
      if (!_isConnected) return null;
      return await reader.getBaudRate();
    } catch (e) {
      log('ReaderCubit() >> getBaudRate() >> Error: $e');
      return null;
    }
  }

  Future<int?> getPower() async {
    try {
      if (!_isConnected) return null;
      return await reader.getPower();
    } catch (e) {
      log('ReaderCubit() >> getPower() >> Error: $e');
      return null;
    }
  }

  Future<int?> getTemperature() async {
    try {
      if (!_isConnected) return null;
      return await reader.getTemperature();
    } catch (e) {
      log('ReaderCubit() >> getTemperature() >> Error: $e');
      return null;
    }
  }

  // Methods to set settings on device
  Future<bool> setPower(int power) async {
    try {
      // Ensure reader is connected before setting power
      if (!_isConnected) {
        bool connected = await ensureConnected();
        if (!connected) return false;
      }

      _power = power;
      bool result = await reader.setPower(power);
      if (result) {
        await saveSettingsToStorage();
        emitSettingsState();
      }
      return result;
    } catch (e) {
      log('ReaderCubit() >> setPower() >> Error: $e');
      return false;
    }
  }

  Future<bool> setFrequencyRegion(int region) async {
    try {
      // Ensure reader is connected before setting frequency region
      if (!_isConnected) {
        bool connected = await ensureConnected();
        if (!connected) return false;
      }

      bool result = await reader.setFrequencyRegion(region);
      if (result) {
        await saveSettingsToStorage();
        emitSettingsState();
      }
      return result;
    } catch (e) {
      log('ReaderCubit() >> setFrequencyRegion() >> Error: $e');
      return false;
    }
  }

  Future<bool> setEpcTidUserMode(int mode) async {
    try {
      // Ensure reader is connected before setting EPC/TID/User mode
      if (!_isConnected) {
        bool connected = await ensureConnected();
        if (!connected) return false;
      }

      bool result = await reader.setEpcTidUserMode(mode);
      if (result) {
        await saveSettingsToStorage();
        emitSettingsState();
      }
      return result;
    } catch (e) {
      log('ReaderCubit() >> setEpcTidUserMode() >> Error: $e');
      return false;
    }
  }

  Future<bool> setBaudRate(int rate) async {
    try {
      // Ensure reader is connected before setting baud rate
      if (!_isConnected) {
        bool connected = await ensureConnected();
        if (!connected) return false;
      }

      bool result = await reader.setBaudRate(rate);
      if (result) {
        await saveSettingsToStorage();
        emitSettingsState();
      }
      return result;
    } catch (e) {
      log('ReaderCubit() >> setBaudRate() >> Error: $e');
      return false;
    }
  }

  // Get reader information
  Future<Map<String, dynamic>> getReaderInfo() async {
    try {
      if (!_isConnected) {
        return {
          'connected': false,
          'version': 'Not connected',
          'temperature': 0,
        };
      }

      final temp = await getTemperature() ?? 0;

      return {
        'connected': true,
        'version': _readerVersion,
        'temperature': temp,
      };
    } catch (e) {
      log('ReaderCubit() >> getReaderInfo() >> Error: $e');
      return {
        'connected': _isConnected,
        'version': _readerVersion,
        'temperature': 0,
        'error': e.toString(),
      };
    }
  }

  // Persistence methods that need to access Cubit methods
  Future<void> initializeFromStorage() async {
    try {
      final storageService = await SettingsStorageService.getInstance();
      final deviceSettings = await storageService.loadDeviceSettings();

      // Set the cached values, but don't apply them yet
      // These will be used as fallbacks if device values can't be read
      _power = deviceSettings['power'];
      _isMoreTag = deviceSettings['isMoreTagsEnabled'];

      // Only emit once with the loaded settings
      emit(
        ReaderLoadedSettingsState(
          power: _power,
          isMoreTag: _isMoreTag,
          frequencyRegion: deviceSettings['frequencyRegion'],
          epcTidUserMode: deviceSettings['epcTidUserMode'],
          baudRate: deviceSettings['baudRate'],
        ),
      );

      // Log successful initialization
      log(
        'ReaderCubit >> Initialized from storage with settings: $deviceSettings',
      );
    } catch (e) {
      log('ReaderCubit >> Error initializing from storage: $e');
    }
  }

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
        power: _power,
        frequencyRegion: frequencyRegion,
        isMoreTagsEnabled: _isMoreTag,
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
      if (!_isConnected) {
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

  // Disconnect from the reader
  Future<bool> disconnectReader() async {
    log('ReaderCubit() >> disconnectReader()');

    if (!_isConnected) {
      log(
        'ReaderCubit() >> disconnectReader() >> Not connected, nothing to disconnect',
      );
      return true;
    }

    // Stop inventory if it's running before disconnecting
    if (_isScanning) {
      try {
        await reader.stopInventory();
        _isScanning = false;
      } catch (e) {
        log(
          'ReaderCubit() >> disconnectReader() >> Error stopping inventory: $e',
        );
        // Continue with disconnect even if stopping inventory fails
      }
    }

    try {
      bool result = await reader.disconnect();
      if (result) {
        _isConnected = false;
        emit(ReaderDisconnectedState());
        return true;
      } else {
        emit(ReaderFailedState(message: 'Failed to disconnect from reader'));
        return false;
      }
    } catch (e) {
      log('ReaderCubit() >> disconnectReader() >> Error: $e');
      emit(ReaderFailedState(message: 'Error disconnecting from reader: $e'));
      return false;
    }
  }

  /// Ensures that the reader is connected
  /// Returns true if connected successfully or already connected
  /// Returns false if connection failed
  Future<bool> ensureConnected() async {
    log('ReaderCubit() >> ensureConnected()');

    if (_isConnected) {
      log('ReaderCubit() >> ensureConnected() >> Already connected');
      return true;
    }

    // Try multiple connection attempts
    for (int attempt = 1; attempt <= 3; attempt++) {
      log(
        'ReaderCubit() >> ensureConnected() >> Connection attempt $attempt/3',
      );
      bool connected = await connectReader();
      if (connected) {
        log(
          'ReaderCubit() >> ensureConnected() >> Successfully connected on attempt $attempt',
        );
        return true;
      }

      // If not the final attempt, wait a bit before trying again
      if (attempt < 3) {
        log(
          'ReaderCubit() >> ensureConnected() >> Connection failed, retrying in 500ms...',
        );
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }

    log('ReaderCubit() >> ensureConnected() >> All connection attempts failed');
    emit(
      ReaderFailedState(
        message: 'Failed to connect to reader after multiple attempts',
      ),
    );
    return false;
  }

  /// Toggles the inventory state (start/stop) - Convenience method
  /// Used by the UI to start/stop inventory with a single method
  Future<void> startStopInventory() async {
    log('ReaderCubit() >> startStopInventory()');
    await toggleInventory();
  }

  // Dispose of resources
  Future<void> dispose() async {
    log('ReaderCubit() >> dispose()');

    // Make sure to stop any ongoing inventory operation
    if (_isScanning) {
      try {
        await reader.stopInventory();
      } catch (e) {
        log('Error stopping inventory during dispose: $e');
      }
      _isScanning = false;
    }

    // Disconnect from the reader
    if (_isConnected) {
      try {
        await disconnectReader();
      } catch (e) {
        log('Error during reader disconnect: $e');
      }
    }

    // Note: we don't call super.close() here to avoid closing the Cubit
    // This allows the Cubit to be reused later if needed
  }

  // Override close to properly clean up resources when the Cubit is closed
  @override
  Future<void> close() async {
    log('ReaderCubit() >> close()');
    await dispose();
    return super.close();
  }
}
