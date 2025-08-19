import 'dart:developer';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:equatable/equatable.dart';
import '../../models/models.dart';
import '../../services/services.dart';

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

    await reader.dispose();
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

      Tag tagTemp = Tag.fromPigeon(InventoryResult(epc: epc, rssi: rssi));
      _addTag(tagTemp);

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
      bool result = await reader.init();
      if (!result) {
        emit(ReaderFailedState(message: 'Failed init'));
      }
      if (result) {
        await getPower();
      }
    } on PlatformException catch (e) {
      emit(ReaderFailedState(message: e.toString()));
      return;
    }

    emit(ReaderDoneInitState());
  }

  // Start / stop inventory
  Future<void> startStopInventory() async {
    isScanning = !isScanning;
    log('ReaderCubit() >> startStopInventory() >> isScanning: $isScanning');

    final action = isScanning ? reader.startInventory : reader.stopInventory;
    final failMessage = isScanning
        ? 'Failed start inventory'
        : 'Failed stop inventory';

    try {
      final result = await action();
      if (result != true) {
        emit(ReaderFailedState(message: failMessage));
        isScanning = !isScanning; // Revert on failure
      }
    } on PlatformException catch (e) {
      emit(ReaderFailedState(message: e.toString()));
      isScanning = !isScanning; // Revert on exception
    }
  }

  Future<void> clear() async {
    tags.clear();
    emit(ReaderResponseInventoryState(tags: tags));
  }

  // Get reader power
  Future<void> getPower() async {
    int? responseReaderPower = await reader.getPower();
    if (responseReaderPower != null) {
      emit(ReaderReadSettingState(power: responseReaderPower));
    } else {
      emit(ReaderFailedState(message: 'Failed get reader power'));
    }
  }

  // Set reader power
  Future<void> setPower(int power) async {
    log('ReaderCubit() >> setPower() >> power: $power');
    if (power < 0 || power > 33) {
      emit(ReaderFailedState(message: 'Power must be between 0 and 33'));
      return;
    }
    late bool result;
    try {
      result = await reader.setPower(power);
    } on Exception catch (e) {
      emit(ReaderFailedState(message: e.toString()));
      return;
    }

    if (result) {
      emit(ReaderReadSettingState(power: power));
    } else {
      emit(ReaderFailedState(message: 'Failed set reader power'));
    }
  }
}
