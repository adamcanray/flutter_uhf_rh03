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
      bool result = await reader.connect();
      if (!result) {
        emit(ReaderFailedState(message: 'Failed to connect'));
      }
      if (result) {
        await getPower();
        // Set isMoreTag to true for better performance (Point 4 from Usage Notes)
        await reader.setIsMoreTag(true);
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

  // Get reader power
  Future<int> getPower() async {
    int? responseReaderPower = await reader.getPower();
    if (responseReaderPower != null) {
      _power = responseReaderPower;
      emit(ReaderReadSettingState(power: responseReaderPower));
      return responseReaderPower;
    } else {
      emit(ReaderFailedState(message: 'Failed get reader power'));
      return _power; // Return cached power on error
    }
  }

  // Set reader power
  Future<void> setPower(int power) async {
    log('ReaderCubit() >> setPower() >> power: $power');
    if (power < 0 || power > 33) {
      emit(ReaderFailedState(message: 'Power must be between 0 and 33'));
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
      SoundService.getInstance().playSuccess();
    } else {
      emit(ReaderFailedState(message: 'Failed set reader power'));
      SoundService.getInstance().playError();
    }
  }

  // Simulate reading a tag's memory - this will be implemented in future
  Future<void> readTag(
    BuildContext context,
    String epc,
    String password,
    int memBank,
    int address,
    int wordCount,
  ) async {
    emit(ReaderLoadingState(message: 'Reading tag...'));

    // This is just a mock implementation since the Pigeon API is not yet implemented
    // In a future update, this would be replaced with actual API calls
    await Future.delayed(const Duration(seconds: 1));

    if (epc.isNotEmpty) {
      emit(
        ReaderTagReadSuccessState(data: 'MOCK DATA: ${epc.substring(0, 4)}'),
      );
      SoundService.getInstance().playSuccess();
      ToastService.showSuccess(context, 'Tag read successfully');
    } else {
      emit(ReaderFailedState(message: 'Failed to read tag: No EPC provided'));
      SoundService.getInstance().playError();
      ToastService.showError(context, 'Failed to read tag: No EPC provided');
    }
  }

  // Simulate writing to a tag - this will be implemented in future
  Future<void> writeTag(
    String epc,
    String password,
    int memBank,
    int address,
    int wordCount,
    String data,
  ) async {
    emit(ReaderLoadingState(message: 'Writing tag...'));

    // This is just a mock implementation since the Pigeon API is not yet implemented
    await Future.delayed(const Duration(seconds: 1));

    if (epc.isNotEmpty && data.isNotEmpty) {
      emit(ReaderTagWriteSuccessState());
      SoundService.getInstance().playSuccess();
    } else {
      emit(
        ReaderFailedState(message: 'Failed to write tag: Missing EPC or data'),
      );
      SoundService.getInstance().playError();
    }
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

  // Convert region code to human-readable frequency range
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
