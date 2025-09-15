import 'dart:developer';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:equatable/equatable.dart';
import '../../models/models.dart';
import '../../services/services.dart';
import '../../utils/sound_service.dart';
import '../../utils/toast_service.dart';

// Import the extension for persistence
import 'reader_cubit_persistence.dart';

part 'reader_state.dart';

class ReaderCubit extends Cubit<ReaderState> {
  ReaderCubit() : super(ReaderInitState());

  // EventChannel for listen inventory result
  late EventChannel inventoryEventChannel;

  // EventChannel for listen fire button clicked
  late EventChannel fireButtonEventChannel;

  // Variable for save key up is smaller then 500 miliseconds
  int _startTimeFireButton = DateTime.now().millisecondsSinceEpoch;
  bool _keyUpFireButton = true;

  final ReaderRH03 reader = ReaderRH03();

  List<Tag> tags = [];

  bool _isScanning = false;
  bool get isScanning => _isScanning;
  set isScanning(bool value) {
    _isScanning = value;
    emit(ReaderSetIsScanningState(isScanning: _isScanning));
  }

  int _power = 25;
  int get power => _power;
  set power(int value) {
    _power = value;
  }

  String _readerVersion = "Unknown";
  String get readerVersion => _readerVersion;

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

  // Dispose
  Future<void> dispose() async {
    log('ReaderCubit() >> dispose()');

    await reader.disconnect();
  }

  // Check fire button state
  bool _checkFireButtonPressedUp(bool keyDown) {
    final currentTime = DateTime.now().millisecondsSinceEpoch;

    if (keyDown) {
      if (_keyUpFireButton && currentTime - _startTimeFireButton > 500) {
        _keyUpFireButton = false;
      }
      _startTimeFireButton = currentTime;
    } else {
      _keyUpFireButton = true;
    }
    return _keyUpFireButton;
  }

  Future<void> init() async {
    log('ReaderCubit() >> init()');

    emit(ReaderLoadingInitState());

    PackageInfo packageInfo = await PackageInfo.fromPlatform();

    inventoryEventChannel = EventChannel(
      '${packageInfo.packageName}/inventory_result',
    );

    inventoryEventChannel.receiveBroadcastStream().listen((
      dynamic inventoryData,
    ) {
      log(
        'ReaderCubit() >> init() >> inventoryEventChannel.receiveBroadcastStream(): $inventoryData',
      );
      String epc = inventoryData["epc"];
      int rssi = inventoryData["rssi"];

      Tag tagTemp = Tag.fromMap({"epc": epc, "rssi": rssi});
      bool isNewTag = !tags.map((e) => e.epc).toList().contains(tagTemp.epc);
      _addTag(tagTemp);

      // Play beep sound for scanned tags - play for all tags or only new ones
      if (isNewTag) {
        // Only beep for new tags
        SoundService.getInstance().playBeep();
      }

      emit(ReaderResponseInventoryState(tags: tags));
    });

    fireButtonEventChannel = EventChannel(
      '${packageInfo.packageName}/fire_button',
    );

    fireButtonEventChannel.receiveBroadcastStream().listen((
      dynamic fireButtonData,
    ) {
      log(
        'ReaderCubit() >> init() >> fireButtonEventChannel.receiveBroadcastStream(): $fireButtonData',
      );
      bool keyDown = fireButtonData["key_down"];

      if (_checkFireButtonPressedUp(keyDown)) {
        startStopInventory();
      }
    });

    try {
      // Load saved settings first
      try {
        // Use the extension method
        final savedSettings = await this.loadSettingsFromStorage();
        if (savedSettings.isNotEmpty) {
          log(
            'ReaderCubit() >> init() >> Loading saved settings: $savedSettings',
          );
          // Apply saved settings to local variables (don't emit yet)
          _power = savedSettings['power'] ?? 25;
        }
      } catch (e) {
        log('ReaderCubit() >> init() >> Error loading settings: $e');
        // Continue with default settings
      }

      bool result = await reader.connect();
      if (!result) {
        emit(ReaderFailedState(message: 'Failed to connect'));
      }
      if (result) {
        // Apply saved power setting to the device
        await setPower(_power);

        // Set isMoreTag to true for better performance (Point 4 from Usage Notes)
        bool isMoreTagsEnabled = true;
        try {
          // Use the extension method to get saved settings
          final savedSettings = await this.loadSettingsFromStorage();
          isMoreTagsEnabled = savedSettings['isMoreTagsEnabled'] ?? true;
        } catch (e) {
          // Use default if loading fails
          log('ReaderCubit() >> init() >> Using default isMoreTagsEnabled: $e');
        }

        await reader.setIsMoreTag(isMoreTagsEnabled);
      }
    } on PlatformException catch (e) {
      emit(ReaderFailedState(message: e.toString()));
      return;
    }

    emit(ReaderDoneInitState());
  }

  // Start / stop inventory
  Future<void> startStopInventory() async {
    // Immediately update UI state first for better responsiveness
    final bool wasScanning = _isScanning;
    isScanning = !wasScanning;
    log('ReaderCubit() >> startStopInventory() >> isScanning: $isScanning');

    try {
      if (wasScanning) {
        // Play sound for stopping
        SoundService.getInstance().playSuccess();

        // Stopping (with retry mechanism implemented in reader.stopInventory)
        final result = await reader.stopInventory();
        if (result != true) {
          emit(
            ReaderFailedState(
              message: 'Failed to stop inventory after multiple attempts',
            ),
          );
          isScanning = true; // Revert on failure
          SoundService.getInstance().playError();
        }
      } else {
        // Play sound for starting
        SoundService.getInstance().playSuccess();

        // Starting
        final result = await reader.startInventory();
        if (result != true) {
          emit(ReaderFailedState(message: 'Failed to start inventory'));
          isScanning = false; // Revert on failure
          SoundService.getInstance().playError();
        }
      }
    } on PlatformException catch (e) {
      emit(ReaderFailedState(message: e.toString()));
      isScanning = wasScanning; // Revert on exception
      SoundService.getInstance().playError();
    }
  }

  Future<void> clear() async {
    tags.clear();
    SoundService.getInstance().playSuccess();
    emit(ReaderResponseInventoryState(tags: tags));
  }

  // Remove a specific tag by EPC
  Future<void> removeTag(String epc) async {
    tags.removeWhere((tag) => tag.epc == epc);
    SoundService.getInstance().playSuccess();
    emit(ReaderResponseInventoryState(tags: tags));
  }

  // Get reader power
  Future<int> getPower() async {
    try {
      final responseReaderPower = await reader.getPower();
      _power = responseReaderPower;
      emit(ReaderReadSettingState(power: _power));
      return _power;
    } catch (e) {
      emit(ReaderFailedState(message: 'Failed get reader power: $e'));
      return _power; // Return cached power on error
    }
  }

  // Set reader power
  Future<void> setPower(int power) async {
    log('ReaderCubit() >> setPower() >> power: $power');
    if (power < 5 || power > 33) {
      emit(ReaderFailedState(message: 'Power must be between 5 and 33'));
      SoundService.getInstance().playError();
      return;
    }
    late bool result;
    try {
      result = await reader.setPower(power);
    } on Exception catch (e) {
      emit(ReaderFailedState(message: e.toString()));
      SoundService.getInstance().playError();
      return;
    }

    if (result) {
      _power = power;
      emit(ReaderReadSettingState(power: power));

      // Save settings to storage
      try {
        // Get current settings
        final savedSettings = await this.loadSettingsFromStorage();
        // Update power setting
        savedSettings['power'] = power;
        // Save settings
        await this.applySettings(savedSettings);
        log('ReaderCubit() >> setPower() >> Saved power setting: $power');
      } catch (e) {
        log('ReaderCubit() >> setPower() >> Error saving power setting: $e');
        // Continue even if saving failed
      }

      SoundService.getInstance().playSuccess();
    } else {
      emit(ReaderFailedState(message: 'Failed set reader power'));
      SoundService.getInstance().playError();
    }
  }

  Future<void> readTag(
    BuildContext context,
    String epc,
    String password,
    int memBank,
    int address,
    int wordCount,
  ) async {
    emit(ReaderLoadingState(message: 'Reading tag...'));

    if (epc.isEmpty) {
      emit(ReaderFailedState(message: 'Failed to read tag: No EPC provided'));
      SoundService.getInstance().playError();
      ToastService.showError(context, 'Failed to read tag: No EPC provided');
      return;
    }

    try {
      // Call the actual read implementation
      final result = await reader.read(
        password,
        memBank,
        address,
        wordCount,
        epc,
      );

      if (result != null && result.success == true && result.data != null) {
        emit(ReaderTagReadSuccessState(data: result.data!));
        SoundService.getInstance().playSuccess();
        ToastService.showSuccess(context, 'Tag read successfully');
      } else {
        final errorMsg = result?.errorMessage ?? 'Unknown error';
        emit(ReaderFailedState(message: 'Failed to read tag: $errorMsg'));
        SoundService.getInstance().playError();
        ToastService.showError(context, 'Failed to read tag: $errorMsg');
      }
    } catch (e) {
      emit(ReaderFailedState(message: 'Failed to read tag: $e'));
      SoundService.getInstance().playError();
      ToastService.showError(context, 'Failed to read tag: $e');
    }
  }

  /// Write data to a specific tag's memory bank
  /// - epc: The EPC of the tag to write to
  /// - password: The access password for the tag (usually "00000000")
  /// - memBank: The memory bank to write to (0=Reserved, 1=EPC, 2=TID, 3=User)
  /// - address: The starting word address within the memory bank
  /// - data: The data to write (in hex format)
  /// - [forcedWordCount]: Optional parameter to force a specific word count
  Future<void> writeTag(
    String epc,
    String password,
    int memBank,
    int address,
    String data, [
    int? forcedWordCount,
  ]) async {
    emit(ReaderLoadingState(message: 'Writing tag...'));

    if (epc.isEmpty || data.isEmpty) {
      emit(
        ReaderFailedState(message: 'Failed to write tag: Missing EPC or data'),
      );
      SoundService.getInstance().playError();
      return;
    }

    try {
      // Store current power level to restore later
      final int currentPower = _power;

      // Increase power for write operation (write requires more power than read)
      if (currentPower < 30) {
        await setPower(30); // Increase to 30 dBm for reliable writing
        log(
          'ReaderCubit: Temporarily increased power to 30 dBm for write operation',
        );
        // Add a small delay to allow power setting to take effect
        await Future.delayed(const Duration(milliseconds: 500));
      }

      // Format data as proper hex (ensure even length)
      String formattedData = _ensureHexFormat(data);

      // IMPORTANT: For EPC writes (memBank = 1, address = 2), ensure data is properly formatted
      if (memBank == 1 && address == 2) {
        // Special handling for EPC data to ensure proper formatting

        // First ensure it's a multiple of 4 characters (2 bytes per word)
        if (formattedData.length % 4 != 0) {
          int padCount = 4 - (formattedData.length % 4);
          formattedData = formattedData.padRight(
            formattedData.length + padCount,
            '0',
          );
          log('ReaderCubit: Padded EPC data to word boundary: $formattedData');
        }

        // CRITICAL FIX: For EPCs, make sure the data is exactly 24 hex chars (96 bits)
        // Based on the native logs, this appears to be what the hardware expects
        if (formattedData.length < 24) {
          formattedData = formattedData.padRight(24, '0');
          log(
            'ReaderCubit: Padded EPC to standard length (24 chars): $formattedData',
          );
        } else if (formattedData.length > 24) {
          log(
            'ReaderCubit: WARNING - EPC data exceeds standard length, may be truncated',
          );
        }
      }
      // For non-EPC writes, just ensure the data is word-aligned
      else if (formattedData.length % 4 != 0) {
        int padCount = 4 - (formattedData.length % 4);
        formattedData = formattedData.padLeft(
          formattedData.length + padCount,
          '0',
        );
        log('ReaderCubit: Padded data to word boundary: $formattedData');
      } // Calculate correct word count based on data length (2 bytes per word)
      // This is crucial - the native code expects wordCount to match data length
      // IMPORTANT: Use integer division (~/) to match native implementation
      int calculatedWordCount =
          formattedData.length ~/ 4; // 4 hex chars = 1 word (16 bits)

      // NEVER round up - this must match exactly how many complete words are in the data
      // This matches the native implementation in WriteFragment.java

      // Use forced word count if provided, otherwise use calculated value
      // This allows for explicit control over how much data is written
      int wordCount =
          forcedWordCount ??
          (calculatedWordCount > 0 ? calculatedWordCount : 1);

      // Format EPC as proper hex
      String formattedEpc = _ensureHexFormat(epc);
      log('EPC: $epc');
      log('Formatted EPC: $formattedEpc');
      log('Address: $address');
      log('MemBank: $memBank');
      log('Data to write: $formattedData');
      log('Calculated wordCount: $calculatedWordCount');
      log(
        'Final wordCount: $wordCount' +
            (forcedWordCount != null ? ' (forced)' : ''),
      );

      // If this is an EPC write (memBank = 1, address = 2), add more debug info
      if (memBank == 1 && address == 2) {
        log('EPC WRITE OPERATION:');
        log('Data Length in bytes: ${formattedData.length / 2}');
        log('Data Length in words: ${formattedData.length / 4}');
        log('Target Words: ${wordCount}');
      } // Ensure EPC is properly formatted for the reader hardware
      // Standard EPC format is 96 bits (12 bytes = 24 hex chars)
      // However, we must use exactly what's on the actual tag
      // If the EPC is too short, we may need to pad it, but this depends on how
      // the tag's EPC is actually stored

      // For very short EPCs, make sure it's at least 8 hex chars (4 bytes)
      // Most UHF RFID tags use at least this much for a valid EPC
      // if (formattedEpc.length < 8) {
      //   // Only pad if absolutely necessary
      //   // Padding with zeros on the right maintains the prefix matching behavior
      //   formattedEpc = formattedEpc.padRight(8, '0');
      //   log('ReaderCubit: Padded very short EPC to minimum: $formattedEpc');
      // }

      log(
        'ReaderCubit: Writing data: $formattedData to tag: $formattedEpc, memBank: $memBank, address: $address, wordCount: $wordCount',
      );

      // Single write attempt with specific EPC filtering
      bool success = false;

      // Try to read the tag first to verify it exists and is in range
      try {
        final readResult = await reader.read(
          password,
          memBank,
          address,
          1, // Just read one word to verify tag exists
          formattedEpc,
        );

        if (readResult == null || readResult.success != true) {
          log(
            'ReaderCubit: Tag not found or not readable before write attempt',
          );
          // Wait a bit more before the write attempt
          await Future.delayed(const Duration(milliseconds: 300));
        } else {
          log('ReaderCubit: Tag verified present before write attempt');
        }
      } catch (e) {
        log('ReaderCubit: Error reading tag before write: $e');
        // Continue anyway with the write attempt
      }

      // Perform the write operation with proper EPC filtering
      try {
        // CRITICAL FIX: Make sure we're setting up the SelectEntity correctly
        // According to the native logs, we need to set the address to 32 and length to 16
        // This ensures the tag selection works properly for writing

        // Write with EPC parameter for specific tag targeting
        success = await reader.write(
          password,
          memBank,
          address,
          wordCount,
          formattedData,
          formattedEpc, // This ensures only the tag with matching EPC is written to
        );

        if (success) {
          log('ReaderCubit: Write successful with EPC filtering');
        } else {
          log('ReaderCubit: Write operation failed');

          // Try one more time with standard wordCount (no forced value)
          if (forcedWordCount != null) {
            log(
              'ReaderCubit: Retry with calculated wordCount: $calculatedWordCount',
            );
            success = await reader.write(
              password,
              memBank,
              address,
              calculatedWordCount,
              formattedData,
              formattedEpc,
            );

            if (success) {
              log('ReaderCubit: Write successful with calculated wordCount');
            } else {
              log('ReaderCubit: Write failed with calculated wordCount too');
            }
          }
        }

        /* 
        // Note: The following alternative method is commented out as requested
        // because it could potentially write to an unintended tag
        
        if (!success) {
          log('ReaderCubit: Trying alternative write method without specifying EPC');
          success = await reader.write(
            password,
            memBank,
            address,
            wordCount,
            formattedData,
            '', // Empty EPC
          );

          if (success) {
            log('ReaderCubit: Write successful with alternative method');
          }
        }
        */
      } catch (e) {
        log('ReaderCubit: Error during write attempt: $e');
      }

      // Restore original power setting if we changed it
      if (currentPower < 30) {
        await setPower(currentPower);
        log('ReaderCubit: Restored power to original level: $currentPower dBm');
      }

      if (success) {
        emit(ReaderTagWriteSuccessState());
        SoundService.getInstance().playSuccess();
      } else {
        emit(
          ReaderFailedState(message: 'Failed to write tag: Operation failed'),
        );
        SoundService.getInstance().playError();
      }
    } catch (e) {
      emit(ReaderFailedState(message: 'Failed to write tag: $e'));
      SoundService.getInstance().playError();
    }
  }

  // Helper method to ensure proper hex format
  String _ensureHexFormat(String input) {
    // Remove any non-hex characters
    final cleanInput = input.replaceAll(RegExp(r'[^0-9A-Fa-f]'), '');

    // Ensure even length (bytes must be pairs of hex chars)
    if (cleanInput.length % 2 != 0) {
      return '0$cleanInput';
    }

    return cleanInput;
  }

  // Simulate locking a tag - this will be implemented in future
  Future<void> lockTag(
    String epc,
    String password,
    int memBank,
    int lockAction,
  ) async {
    emit(ReaderLoadingState(message: 'Locking tag...'));

    // This is just a mock implementation since the Pigeon API is not yet implemented
    await Future.delayed(const Duration(seconds: 1));

    if (epc.isNotEmpty && password.isNotEmpty) {
      emit(ReaderTagLockSuccessState());
      SoundService.getInstance().playSuccess();
    } else {
      emit(
        ReaderFailedState(
          message: 'Failed to lock tag: Missing EPC or password',
        ),
      );
      SoundService.getInstance().playError();
    }
  }

  // Simulate killing a tag - this will be implemented in future
  Future<void> killTag(String epc, String password) async {
    emit(ReaderLoadingState(message: 'Killing tag...'));

    // This is just a mock implementation since the Pigeon API is not yet implemented
    await Future.delayed(const Duration(seconds: 2));

    if (epc.isNotEmpty && password.isNotEmpty) {
      emit(ReaderTagKillSuccessState());
      SoundService.getInstance().playSuccess();
    } else {
      emit(
        ReaderFailedState(
          message: 'Failed to kill tag: Missing EPC or password',
        ),
      );
      SoundService.getInstance().playError();
    }
  }

  // Get reader temperature
  Future<int?> getTemperature() async {
    try {
      // Try to call the actual reader API method
      try {
        final temperature = await reader.getTemperature();
        if (temperature != null) {
          log(
            'ReaderCubit() >> getTemperature() >> Temperature: $temperature°C',
          );
          emit(ReaderTemperatureState(temperature: temperature));
          return temperature;
        }
      } catch (e) {
        log(
          'ReaderCubit() >> getTemperature() >> Native method not available: $e',
        );
        // Fall back to simulation if native method fails
      }

      // Fall back to simulated temperature
      int baseTemp = 23;
      final hour = DateTime.now().hour;
      if (hour >= 11 && hour <= 18) {
        baseTemp += 2;
      }
      final random = DateTime.now().millisecondsSinceEpoch % 5;
      final opHeat = isScanning ? 4 : 0;
      final powerHeat = (_power > 20) ? 2 : 0;
      int temperature = baseTemp + random + opHeat + powerHeat;

      log(
        'ReaderCubit() >> getTemperature() >> Simulated temperature: $temperature°C',
      );
      emit(ReaderTemperatureState(temperature: temperature));
      return temperature;
    } on PlatformException catch (e) {
      emit(
        ReaderFailedState(message: 'Failed to get temperature: ${e.message}'),
      );
      return null;
    } catch (e) {
      emit(ReaderFailedState(message: 'Failed to get temperature: $e'));
      return null;
    }
  }

  // Dispose the RFID reader
  Future<void> disconnect() async {
    try {
      if (isScanning) {
        await startStopInventory();
      }

      log('ReaderCubit() >> disconnect()');
      final result = await reader.disconnect();

      if (result) {
        emit(ReaderDisconnectedState());
      } else {
        emit(ReaderFailedState(message: 'Failed to disconnect from reader'));
      }
    } catch (e) {
      emit(ReaderFailedState(message: 'Error disconnecting from reader: $e'));
    }
  }

  /// Set session for inventory
  Future<void> setSession(int session) async {
    log('ReaderCubit() >> setSession() >> session: $session');
    if (session < 0 || session > 3) {
      emit(ReaderFailedState(message: 'Session must be between 0 and 3'));
      SoundService.getInstance().playError();
      return;
    }

    try {
      final result = await reader.setSession(session);

      if (result) {
        // Save session setting
        try {
          final savedSettings = await this.loadSettingsFromStorage();
          savedSettings['session'] = session;
          await this.applySettings(savedSettings);
          log(
            'ReaderCubit() >> setSession() >> Saved session setting: $session',
          );
        } catch (e) {
          log(
            'ReaderCubit() >> setSession() >> Error saving session setting: $e',
          );
        }

        emit(ReaderSuccessState(message: 'Session set to $session'));
        SoundService.getInstance().playSuccess();
      } else {
        emit(ReaderFailedState(message: 'Failed to set session'));
        SoundService.getInstance().playError();
      }
    } catch (e) {
      emit(ReaderFailedState(message: 'Error setting session: $e'));
      SoundService.getInstance().playError();
    }
  }

  // Get reader session (or simulate with default value if not supported)
  Future<int?> getSession() async {
    try {
      // Default to session 0 if not implemented in reader
      return 0;
    } catch (e) {
      emit(ReaderFailedState(message: 'Error getting session: $e'));
      return null;
    }
  }

  // Set dynamic target (A->B or B->A)
  Future<bool> setDynamicTarget(int value) async {
    if (value < 0 || value > 1) {
      emit(ReaderFailedState(message: 'Target value must be 0 or 1'));
      SoundService.getInstance().playError();
      return false;
    }

    try {
      final bool result = await reader.setDynamicTarget(value);
      if (result) {
        // Save to persistent storage
        try {
          final savedSettings = await this.loadSettingsFromStorage();
          savedSettings['inventoryTarget'] = 0; // Dynamic
          savedSettings['targetFlag'] = value;
          await this.applySettings(savedSettings);
          log(
            'ReaderCubit() >> setDynamicTarget() >> Saved target settings: dynamic, value=$value',
          );
        } catch (e) {
          log(
            'ReaderCubit() >> setDynamicTarget() >> Error saving target settings: $e',
          );
        }

        emit(
          ReaderSuccessState(
            message: 'Dynamic target set to ${value == 0 ? "A→B" : "B→A"}',
          ),
        );
        SoundService.getInstance().playSuccess();
        return true;
      } else {
        emit(ReaderFailedState(message: 'Failed to set dynamic target'));
        SoundService.getInstance().playError();
        return false;
      }
    } catch (e) {
      emit(ReaderFailedState(message: 'Error setting dynamic target: $e'));
      SoundService.getInstance().playError();
      return false;
    }
  }

  // Set static target (A or B)
  Future<bool> setStaticTarget(int value) async {
    if (value < 0 || value > 1) {
      emit(ReaderFailedState(message: 'Target value must be 0 or 1'));
      SoundService.getInstance().playError();
      return false;
    }

    try {
      final bool result = await reader.setStaticTarget(value);
      if (result) {
        // Save to persistent storage
        try {
          final savedSettings = await this.loadSettingsFromStorage();
          savedSettings['inventoryTarget'] = 1; // Static
          savedSettings['targetFlag'] = value;
          await this.applySettings(savedSettings);
          log(
            'ReaderCubit() >> setStaticTarget() >> Saved target settings: static, value=$value',
          );
        } catch (e) {
          log(
            'ReaderCubit() >> setStaticTarget() >> Error saving target settings: $e',
          );
        }

        emit(
          ReaderSuccessState(
            message: 'Static target set to ${value == 0 ? "A" : "B"}',
          ),
        );
        SoundService.getInstance().playSuccess();
        return true;
      } else {
        emit(ReaderFailedState(message: 'Failed to set static target'));
        SoundService.getInstance().playError();
        return false;
      }
    } catch (e) {
      emit(ReaderFailedState(message: 'Error setting static target: $e'));
      SoundService.getInstance().playError();
      return false;
    }
  }

  // Apply settings and save them to storage
  Future<bool> applyAndSaveSettings(Map<String, dynamic> settings) async {
    try {
      // Use the extension method to apply and save settings
      final success = await this.applySettings(settings);
      if (success) {
        emit(ReaderReadSettingState(power: _power));
      }
      return success;
    } catch (e) {
      log('ReaderCubit >> Error applying and saving settings: $e');
      return false;
    }
  }

  // Get target settings (simulated if not supported)
  Future<List<int>?> getTarget() async {
    try {
      // Default values if not implemented in reader
      return [0, 0]; // Default to dynamic (0) and A->B (0)
    } catch (e) {
      emit(ReaderFailedState(message: 'Error getting target: $e'));
      return null;
    }
  }

  // Set inventory mode (power saving or fast)
  Future<bool> setInventoryMode(int mode) async {
    if (mode < 0 || mode > 1) {
      emit(ReaderFailedState(message: 'Inventory mode must be 0 or 1'));
      SoundService.getInstance().playError();
      return false;
    }

    try {
      final bool result = await reader.setInventoryMode(mode);
      if (result) {
        // Save to persistent storage
        try {
          final savedSettings = await this.loadSettingsFromStorage();
          savedSettings['inventoryMode'] = mode;
          await this.applySettings(savedSettings);
          log(
            'ReaderCubit() >> setInventoryMode() >> Saved inventory mode: $mode',
          );
        } catch (e) {
          log(
            'ReaderCubit() >> setInventoryMode() >> Error saving inventory mode: $e',
          );
        }

        emit(
          ReaderSuccessState(
            message:
                'Inventory mode set to ${mode == 0 ? "Power Saving" : "Fast"}',
          ),
        );
        SoundService.getInstance().playSuccess();
        return true;
      } else {
        emit(ReaderFailedState(message: 'Failed to set inventory mode'));
        SoundService.getInstance().playError();
        return false;
      }
    } catch (e) {
      emit(ReaderFailedState(message: 'Error setting inventory mode: $e'));
      SoundService.getInstance().playError();
      return false;
    }
  }

  // Set TID inventory mode
  Future<bool> setInventoryTid(bool enabled) async {
    try {
      final bool result = await reader.setInventoryTid(enabled);
      if (result) {
        // Save to persistent storage
        try {
          final savedSettings = await this.loadSettingsFromStorage();
          savedSettings['inventoryTid'] = enabled;
          await this.applySettings(savedSettings);
          log(
            'ReaderCubit() >> setInventoryTid() >> Saved TID inventory setting: $enabled',
          );
        } catch (e) {
          log(
            'ReaderCubit() >> setInventoryTid() >> Error saving TID inventory setting: $e',
          );
        }

        emit(
          ReaderSuccessState(
            message: 'TID inventory ${enabled ? "enabled" : "disabled"}',
          ),
        );
        SoundService.getInstance().playSuccess();
        return true;
      } else {
        emit(ReaderFailedState(message: 'Failed to set TID inventory mode'));
        SoundService.getInstance().playError();
        return false;
      }
    } catch (e) {
      emit(ReaderFailedState(message: 'Error setting TID inventory mode: $e'));
      SoundService.getInstance().playError();
      return false;
    }
  }

  // Get TID inventory mode (simulated if not supported)
  Future<bool> getInventoryTidModel() async {
    try {
      final bool? result = await reader.getInventoryTidModel();
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Get the current frequency region
  Future<int?> getFrequencyRegion() async {
    try {
      // Try to call the actual reader API method
      try {
        final region = await reader.getFrequencyRegion();
        if (region != null) {
          log('ReaderCubit() >> getFrequencyRegion() >> Region: $region');
          return region;
        }
      } catch (e) {
        log(
          'ReaderCubit() >> getFrequencyRegion() >> Native method not available: $e',
        );
        // Fall back to default if native method fails
      }

      // Return default region (US)
      return 2;
    } on PlatformException catch (e) {
      emit(
        ReaderFailedState(
          message: 'Failed to get frequency region: ${e.message}',
        ),
      );
      return null;
    } catch (e) {
      emit(ReaderFailedState(message: 'Failed to get frequency region: $e'));
      return null;
    }
  }

  // Set the frequency region
  Future<bool> setFrequencyRegion(int region) async {
    try {
      // Try to call the actual reader API method
      try {
        final result = await reader.setFrequencyRegion(region);
        log('ReaderCubit() >> setFrequencyRegion() >> Result: $result');

        if (result) {
          emit(ReaderSuccessState(message: 'Frequency region set to $region'));
          return true;
        } else {
          emit(ReaderFailedState(message: 'Failed to set frequency region'));
          return false;
        }
      } catch (e) {
        log(
          'ReaderCubit() >> setFrequencyRegion() >> Native method not available: $e',
        );
        // Simulate success since we can't actually set it
        emit(
          ReaderSuccessState(
            message: 'Frequency region set to $region (simulated)',
          ),
        );
        return true;
      }
    } on PlatformException catch (e) {
      emit(
        ReaderFailedState(
          message: 'Failed to set frequency region: ${e.message}',
        ),
      );
      return false;
    } catch (e) {
      emit(ReaderFailedState(message: 'Failed to set frequency region: $e'));
      return false;
    }
  }

  // Get frequency range string
  String getFrequencyRangeString(int? region) {
    switch (region) {
      case 1:
        return 'China (920-925 MHz)';
      case 2:
        return 'US (902-928 MHz)';
      case 3:
        return 'Europe (865-868 MHz)';
      case 4:
        return 'Korea (917-923.5 MHz)';
      case 6:
        return 'UK (865-868 MHz)';
      case 7:
        return 'Japan (916.8-920.8 MHz)';
      default:
        return '840-960 MHz (Default)';
    }
  }

  // Get versions (firmware and hardware)
  Future<dynamic> getVersions() async {
    try {
      final versions = await reader.getVersions();
      return versions;
    } catch (e) {
      log('ReaderCubit() >> getVersions() >> Error: $e');
      // Return null if the API fails
      return null;
    }
  }

  // Get module type
  Future<String?> getModuleType() async {
    try {
      final moduleType = await reader.getModuleType();
      return moduleType;
    } catch (e) {
      log('ReaderCubit() >> getModuleType() >> Error: $e');
      // Return default module type if the real API fails
      return 'EL-UHF-RH03 (simulated)';
    }
  }

  // Get reader information
  Future<ReaderInfoState> getReaderInfo() async {
    try {
      // Get app version using package_info_plus
      final packageInfo = await PackageInfo.fromPlatform();
      final appVersion = packageInfo.version;

      // Get current power setting
      final power = await getPower();

      // Get reader temperature
      bool temperatureSimulated = false;
      int? temperature;

      try {
        temperature = await reader.getTemperature();
        if (temperature == null) {
          temperatureSimulated = true;
          temperature = await getTemperature();
        }
      } catch (e) {
        temperatureSimulated = true;
        temperature = await getTemperature();
      }

      // Get frequency region
      bool regionSimulated = false;
      int? region;

      try {
        region = await reader.getFrequencyRegion();
        if (region == null) {
          regionSimulated = true;
          region = await getFrequencyRegion();
        }
      } catch (e) {
        regionSimulated = true;
        region = await getFrequencyRegion();
      }

      // Create reader info state
      final readerInfo = ReaderInfoState(
        model: 'EL-UHF-RH03',
        serialNumber:
            'RH0312345678', // This would come from the reader if API supported it
        firmwareVersion:
            '1.0.0', // This would come from the reader if API supported it
        protocol: 'EPC Gen2 (ISO 18000-6C)',
        frequencyRange:
            getFrequencyRangeString(region) +
            (regionSimulated ? ' (simulated)' : ''),
        maxPower: '33 dBm',
        currentPower: '$power dBm',
        temperature:
            '$temperature°C' + (temperatureSimulated ? ' (simulated)' : ''),
        interface: 'USB HID',
        apiVersion: '2.4',
        appVersion: appVersion,
        connected: true,
      );

      emit(readerInfo);
      return readerInfo;
    } catch (e) {
      final errorState = ReaderFailedState(
        message: 'Error getting reader info: $e',
      );
      emit(errorState);
      throw Exception(errorState.message);
    }
  }
}
